#!/usr/bin/env node

import { createHash } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolDir = dirname(fileURLToPath(import.meta.url));
const root = resolve(toolDir, "../..");
const datasetDir = resolve(root, "raw/domains/real-estate/beijing-new-homes/v1");
const dataPath = resolve(datasetDir, "data.json");
const manifestPath = resolve(datasetDir, "manifest.json");
const provenancePath = resolve(datasetDir, "provenance.json");
const registryPath = resolve(root, "state/datasets.json");
const schemaPath = resolve(root, "schemas/real-estate-project.v1.schema.json");

const readJson = async (path) => JSON.parse(await readFile(path, "utf8"));
const digest = (text) => createHash("sha256").update(text).digest("hex");
const fact = (label, value, evidence = "submitted") => ({ label, value, evidence });

function dossier(project) {
  const ambiguous = ["conflicting-address", "related-name", "sales-center"].includes(
    project.location_match,
  );
  const evidenceName = {
    "partially-verified": "部分核验",
    unverified: "待核验",
    conflicted: "存在冲突",
  }[project.verification_status] ?? "待核验";
  const locationEvidence = ambiguous ? "conflicted" : "map-verified";
  const range = `${project.area_min_sqm}—${project.area_max_sqm}㎡`;
  const price = `${project.price_min_wan_sqm}—${project.price_max_wan_sqm} 万元/㎡`;
  const total = `${project.total_min_wan}—${project.total_max_wan}万元`;
  return {
    format_version: "1.0",
    overview:
      `${project.display_name}位于${project.district}${project.submarket}，当前快照记录的面积段为${range}、` +
      `参考总价为${total}，项目状态为“${project.claimed_status}”。` +
      `本档案把已提交市场信息、百度位置核验和待补规划字段分开呈现；当前整体证据状态为“${evidenceName}”。`,
    project_facts: [
      fact("开发商品牌", project.developer),
      fact("项目位置", project.address, locationEvidence),
      fact("行政区", project.district, "derived"),
      fact("板块", project.submarket, "submitted"),
      fact("声称入市", project.claimed_launch, "submitted"),
      fact("销售状态", project.claimed_status, project.verification_status === "conflicted" ? "conflicted" : "submitted"),
      fact("产权年限", "待补权威资料", "unverified"),
      fact("交付标准", "待补权威资料", "unverified"),
      fact("物业公司", "待补权威资料", "unverified"),
    ],
    land_planning: [
      fact("地块编号", "待补土地出让文件", "unverified"),
      fact("用地性质", "待补土地出让文件", "unverified"),
      fact("占地面积", "待补权威资料", "unverified"),
      fact("建筑面积", "待补权威资料", "unverified"),
      fact("容积率", "待补权威资料", "unverified"),
      fact("绿化率", "待补权威资料", "unverified"),
      fact("建筑控高", "待补报规资料", "unverified"),
      fact("住宅楼栋数", "待补报规资料", "unverified"),
      fact("总户数", "待补报规资料", "unverified"),
    ],
    location_access: [
      fact("环线位置", "待核", "unverified"),
      fact("轨道交通", "待核站点与步行距离", "unverified"),
      fact("百度位置结果", project.address, locationEvidence),
      fact("位置匹配", project.location_match, locationEvidence),
      fact("坐标用途", "POI中心仅用于地图定向，不代表宗地红线或入口", "derived"),
    ],
    product: [
      fact("主力面积段", range),
      fact("参考单价", price),
      fact("参考总价", total),
      fact("户型与朝向", project.layout_claim),
      fact("梯户比", "待补楼栋表", "unverified"),
      fact("层高", "待补报规或交付资料", "unverified"),
      fact("外立面", "待补报规或开发商资料", "unverified"),
      fact("车位配比", "待补报规资料", "unverified"),
    ],
    timeline: [
      {
        date: project.claimed_launch,
        event: "来源所称入市节点",
        detail: project.claimed_status,
        evidence: project.verification_status === "conflicted" ? "conflicted" : "submitted",
      },
      {
        date: project.location_checked_at,
        event: "百度 POI 核验",
        detail: `${project.address}；${project.location_match}`,
        evidence: locationEvidence,
      },
      {
        date: "2026-08-08",
        event: "MoonProp 快照",
        detail: "写入版本化候选数据；价格、库存、报规与户型仍需逐项复核",
        evidence: "derived",
      },
    ],
    strengths: [
      `面积与预算观察：${range}、${total}，与当前默认筛选存在区间交集。`,
      `产品线索：${project.layout_claim}`,
      `地图可定向到${project.district}${project.submarket}的百度 POI。`,
    ],
    risks: [
      project.verification_note,
      "项目级价格和面积区间不能证明存在一套同时满足条件的实时可售房源。",
      ambiguous
        ? "当前地图点属于冲突地址、关联名称或营销中心，进入距离评分前必须替换为已核入口或宗地。"
        : "百度 POI 中心不是宗地、楼栋或入口边界，通勤与水系距离仍需用核验几何重算。",
    ],
    next_checks: [
      "北京市住建委：核对项目、预售证、楼栋和可售房屋状态。",
      "土地与报规：补齐地块编号、占地、建面、容积率、控高、楼栋和户数。",
      "产品资料：补齐楼栋—户型分布、梯户比、层高、朝向、交付和物业信息。",
      "现场核验：确认入口、周边界面、噪声遮挡、楼间距和真实步行接驳。",
    ],
  };
}

const data = await readJson(dataPath);
if (data.version !== "1.3.0" || data.projects.length !== 34) {
  throw new Error("dossier upgrade expects canonical property dataset v1.3.0 with 34 projects");
}
const next = {
  ...data,
  version: "1.4.0",
  projects: data.projects.map((project) => ({ ...project, dossier: dossier(project) })),
};
const canonical = `${JSON.stringify(next, null, 2)}\n`;
const sha256 = digest(canonical);

if (!process.argv.includes("--write")) {
  console.log(JSON.stringify({ version: next.version, projects: next.projects.length, dossier_count: next.projects.filter((p) => p.dossier).length, sha256 }, null, 2));
  process.exit(0);
}

const [manifest, provenance, registry, schema] = await Promise.all([
  readJson(manifestPath),
  readJson(provenancePath),
  readJson(registryPath),
  readJson(schemaPath),
]);
manifest.version = "1.4.0";
manifest.sha256 = sha256;
provenance.version = "1.4.0";
provenance.known_limits.push(
  "Version 1.4 dossier fields marked 待补/待核 are explicit research gaps, not missing values to infer.",
);
registry.datasets.find((item) => item.id === next.dataset_id).version = "1.4.0";
schema.properties.version.const = "1.4.0";

await Promise.all([
  writeFile(dataPath, canonical),
  writeFile(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`),
  writeFile(provenancePath, `${JSON.stringify(provenance, null, 2)}\n`),
  writeFile(registryPath, `${JSON.stringify(registry, null, 2)}\n`),
  writeFile(schemaPath, `${JSON.stringify(schema, null, 2)}\n`),
]);
console.log(JSON.stringify({ written: true, version: next.version, projects: next.projects.length, dossier_count: next.projects.length, sha256 }, null, 2));
