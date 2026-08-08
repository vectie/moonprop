#!/usr/bin/env node

import { readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolDir = dirname(fileURLToPath(import.meta.url));
const root = resolve(toolDir, "../..");
const datasetDir = resolve(root, "raw/domains/real-estate/beijing-new-homes/v1");
const dataPath = resolve(datasetDir, "data.json");
const poiPath = resolve(datasetDir, "baidu-poi-verification.json");
const coordinatePath = resolve(datasetDir, "baidu-uid-coordinates.json");

const poiRecords = [
  { id: "yihai-yunsong", query: "海开·颐海澐颂", result_name: "颐海澐颂", address: "北京市海淀区西北旺(地区)镇丰滢西路用友产业园东区南190米", match_quality: "normalized-name", baidu_uid: "2ae00a1bb5a14546cc06a4f8", bd09mc: [12941100, 4848530] },
  { id: "beijing-yu-haiyue", query: "北京隅海岄", result_name: "北京隅·海岄", address: "北京市海淀区宝山中路东侧约300米", match_quality: "normalized-name", baidu_uid: "0a76bd1ac1b23552a0acc4c3", bd09mc: [12938900, 4828460] },
  { id: "huaxi-yunjin", query: "金隅·花溪云锦", result_name: "金隅花溪云锦", address: "北京市通州区九棵树街道怡乐北街3号", match_quality: "normalized-name", baidu_uid: "60f1a7ed50f1ace54bcc4a63", bd09mc: [12986600, 4823070] },
  { id: "chaotang-lanyue", query: "朝棠揽阅", result_name: "招商朝棠揽阅", address: "北京市通州区永顺镇八里桥建材市场", match_quality: "normalized-name", baidu_uid: "12299d7a5ab00bc508a8d46e", bd09mc: [12984900, 4826300] },
  { id: "jingxi-runfu", query: "京熙润府", result_name: "京熙润府", address: "北京房山拱辰街道东羊庄村", match_quality: "conflicting-address", baidu_uid: "4fbbabd7f2686730a21de953", bd09mc: [12932300, 4799760] },
  { id: "longyue-haixu", query: "龙樾海序 东小口", result_name: "北京城建七建设工程有限公司昌平东小口龙樾海序项目部", address: "北京市昌平区东小口(地区)镇北京金隅商品混凝土搅拌站西北124米", match_quality: "related-name", baidu_uid: "77c4c25c74cc84dc4bcc4a0b", bd09mc: [12955645, 4847400] },
  { id: "changan-huaxifu-jinan", query: "长安华曦府·金安 门头沟", result_name: "长安华曦府·金安", address: "北京市门头沟区西苑路", match_quality: "exact-name", baidu_uid: "907e93e6e693fc170c0a70ac", bd09mc: [12929100, 4826730] },
  { id: "longhu-chenhan", query: "龙湖宸翰", result_name: "龙湖宸翰", address: "北京市顺义区光明北街北京顺义宾馆东南侧", match_quality: "exact-name", baidu_uid: "ae7588f847dfbbcb9ee32105", bd09mc: [12986600, 4858290] },
  { id: "longhu-chenyu", query: "龙湖宸裕", result_name: "龙湖宸裕", address: "北京市顺义区光明北街北京顺义宾馆东侧约50米", match_quality: "exact-name", baidu_uid: "9a8ad4a83adbb363e81e9721", bd09mc: [12987000, 4858240] },
  { id: "langyue-hefeng", query: "朗月和风", result_name: "绿城·朗月和风", address: "北京市大兴区兴丰街道兴旺公园东303米", match_quality: "normalized-name", baidu_uid: "42e12d51aa16b4a27f29bd2b", bd09mc: [12949100, 4801630] },
  { id: "xihongmen-xiangshuwan", query: "西红门橡树湾", result_name: "橡树湾", address: "北京市大兴区福伟路四条与福兴路交叉口西北260米", match_quality: "related-name", baidu_uid: "81f22c88e2e3de9c0a1cc794", bd09mc: [12953400, 4808250] },
  { id: "guoyue-tiansong", query: "国樾天颂", result_name: "国樾天颂", address: "北京市密云区密云万象汇向东约500米", match_quality: "exact-name", baidu_uid: "562c9bbbbe2e69c6c9c3db5e", bd09mc: [13007900, 4891550] },
].map((record) => ({
  ...record,
  url: `https://map.baidu.com/poi/${encodeURIComponent(record.result_name)}?uid=${record.baidu_uid}`,
}));

const projects = [
  { id: "yihai-yunsong", name: "海开·颐海澐颂", developer: "海开控股", display_name: "海开·颐海澐颂", district: "海淀区", submarket: "永丰南", price_min_wan_sqm: 9.3, price_max_wan_sqm: 9.3, area_min_sqm: 97, area_max_sqm: 171, total_min_wan: 900, total_max_wan: 1590, claimed_launch: "2025-03", claimed_status: "在售；来源称已网签623/752套", layout_claim: "来源称全系南北通透；具体楼栋户型待核", summary: "海淀永丰南改善候选，千万预算仅覆盖入门面积段。", source_sections: ["海淀区"], verification_status: "partially-verified", verification_note: "海开控股资料和百度规范名POI支持项目身份；价格、网签套数、得房率与当前库存仍需住建委及具体楼栋复核。" },
  { id: "beijing-yu-haiyue", name: "北京隅·海岄", developer: "金隅地产", display_name: "金隅地产·北京隅·海岄", district: "海淀区", submarket: "四季青/宝山", price_min_wan_sqm: 8.5, price_max_wan_sqm: 9.0, area_min_sqm: 108, area_max_sqm: 145, total_min_wan: 918, total_max_wan: 1305, claimed_launch: "2026", claimed_status: "在售（来源声称）", layout_claim: "来源称全部南北通透纯板；具体户型待核", summary: "海淀宝山低密改善候选，千万内主要覆盖108㎡入门户型。", source_sections: ["海淀区"], verification_status: "partially-verified", verification_note: "金隅披露与百度规范名POI支持项目身份和宝山位置；开盘、价格、库存及全系通透声明仍需许可证与户型图复核。" },
  { id: "huaxi-yunjin", name: "金隅·花溪云锦", developer: "金隅地产", display_name: "金隅·花溪云锦", district: "通州区", submarket: "土桥", price_min_wan_sqm: 4.5, price_max_wan_sqm: 5.8, area_min_sqm: 108, area_max_sqm: 153, total_min_wan: 572, total_max_wan: 890, claimed_launch: "2025-05", claimed_status: "在售（来源声称）", layout_claim: "来源称全明通透四居；具体户型待核", summary: "通州土桥改善候选，用户给出的全部总价范围低于千万。", source_sections: ["通州区"], verification_status: "partially-verified", verification_note: "金隅披露和百度规范名POI支持项目身份；价格、面积、当前库存与通透声明仍需官方楼盘表复核。" },
  { id: "chaotang-lanyue", name: "朝棠揽阅", developer: "招商蛇口", display_name: "招商·朝棠揽阅", district: "通州区", submarket: "八里桥", price_min_wan_sqm: 5.36, price_max_wan_sqm: 5.86, area_min_sqm: 70, area_max_sqm: 124, total_min_wan: 390, total_max_wan: 750, claimed_launch: "2025-07", claimed_status: "在售；来源称去化72.4%", layout_claim: "来源称南北双观景飘窗；具体朝向待核", summary: "通州八里桥刚改候选，100㎡以上产品在千万预算内。", source_sections: ["通州区"], verification_status: "unverified", verification_note: "百度结果规范为招商朝棠揽阅并标注在建；去化率、价格、库存和户型声明尚未完成官方复核。" },
  { id: "jingxi-runfu", name: "京熙润府", developer: "开发商待核", display_name: "开发商待核·京熙润府", district: "房山区", submarket: "良乡大学城", price_min_wan_sqm: 3.2, price_max_wan_sqm: 3.7, area_min_sqm: 79, area_max_sqm: 124, total_min_wan: 253, total_max_wan: 458, claimed_launch: "2024-03", claimed_status: "尾盘；来源称去化88%", layout_claim: "来源称板楼南北通透；具体户型待核", summary: "房山良乡大学城低总价候选；原表误列在通州区段。", source_sections: ["通州区", "房山区"], verification_status: "conflicted", verification_note: "百度同名POI位于房山拱辰街道，与原表通州区分组冲突；规范化到房山区，开发商、去化率和当前尾盘库存待核。" },
  { id: "longyue-haixu", name: "龙樾海序", developer: "北京城建集团", display_name: "北京城建·龙樾海序", district: "昌平区", submarket: "东小口", price_min_wan_sqm: 5.4, price_max_wan_sqm: 5.4, area_min_sqm: 68, area_max_sqm: 122, total_min_wan: 350, total_max_wan: 750, claimed_launch: "2026-05", claimed_status: "在售；来源称热销", layout_claim: "户型通透性待核", summary: "昌平东小口刚改候选，用户资料同时提示容积率与维权风险需谨慎。", source_sections: ["昌平区"], verification_status: "conflicted", verification_note: "北京城建资料支持项目身份，但百度采用东小口项目部关联POI而非确认宗址；价格、热销与维权相关声明均待权威证据复核。" },
  { id: "changan-huaxifu-jinan", name: "长安华曦府·金安", developer: "中国电建地产", display_name: "中国电建地产·长安华曦府·金安", district: "门头沟区", submarket: "四道桥/S1线", price_min_wan_sqm: 4.5, price_max_wan_sqm: 5.8, area_min_sqm: 78, area_max_sqm: 118, total_min_wan: 370, total_max_wan: 680, claimed_launch: "2025-12", claimed_status: "在售；来源称首期售罄加推", layout_claim: "来源称南北通透全明户型；具体楼栋待核", summary: "门头沟四道桥轨道改善候选，全部面积段低于千万。", source_sections: ["门头沟区"], verification_status: "partially-verified", verification_note: "中国电建地产项目页与百度同名POI支持项目身份和门头沟位置；价格、售罄加推、得房率和户型声明仍需官方复核。" },
  { id: "longhu-chenhan", name: "龙湖宸翰", developer: "龙湖集团", display_name: "龙湖宸翰", district: "顺义区", submarket: "东风商场", price_min_wan_sqm: 4.04, price_max_wan_sqm: 4.04, area_min_sqm: 97, area_max_sqm: 165, total_min_wan: 392, total_max_wan: 667, claimed_launch: "2025-09", claimed_status: "在售；来源称去化74%", layout_claim: "洋房与小高层；具体通透性待核", summary: "顺义主城改善候选，大户型总价仍低于千万。", source_sections: ["顺义区"], verification_status: "unverified", verification_note: "百度同名POI支持位置方向；开发主体、价格、去化率、库存及轨道规划声明尚未完成官方复核。" },
  { id: "longhu-chenyu", name: "龙湖宸裕", developer: "龙湖集团", display_name: "龙湖宸裕", district: "顺义区", submarket: "东风商场", price_min_wan_sqm: 4.5, price_max_wan_sqm: 4.5, area_min_sqm: 99, area_max_sqm: 189, total_min_wan: 445, total_max_wan: 850, claimed_launch: "2026-07", claimed_status: "新取证；在售（来源声称）", layout_claim: "洋房与小高层；具体通透性待核", summary: "顺义主城2026年候选，用户资料称刚取证在售。", source_sections: ["顺义区"], verification_status: "unverified", verification_note: "百度同名POI支持位置方向；新取证、当前在售、价格和库存需在住建委项目与预售许可信息中复核。" },
  { id: "langyue-hefeng", name: "朗月和风", developer: "绿城中国", display_name: "绿城·朗月和风", district: "大兴区", submarket: "黄村", price_min_wan_sqm: 4.7, price_max_wan_sqm: 5.3, area_min_sqm: 86, area_max_sqm: 125, total_min_wan: 404, total_max_wan: 663, claimed_launch: "2026-06拿地", claimed_status: "尚未开盘；原表同时写待售/在售", layout_claim: "来源称南北纯板、四叶草户型；尚待户型图核验", summary: "大兴黄村待开候选，原始资料把拿地时间与开盘状态混在一起。", source_sections: ["大兴区"], verification_status: "conflicted", verification_note: "百度规范名POI支持项目方向，但2026-06拿地不能视为开盘；在取得明确开盘或预售证据前按尚未开盘处理。" },
  { id: "xihongmen-xiangshuwan", name: "西红门橡树湾", developer: "华润置地", display_name: "华润置地·西红门橡树湾", district: "大兴区", submarket: "西红门", price_min_wan_sqm: 5.2, price_max_wan_sqm: 5.2, area_min_sqm: 73, area_max_sqm: 168, total_min_wan: 380, total_max_wan: 874, claimed_launch: "2024续销", claimed_status: "在售（来源声称）", layout_claim: "板楼；具体通透性待核", summary: "大兴西红门大盘续销候选，部分期数开盘时间早于2024。", source_sections: ["大兴区"], verification_status: "conflicted", verification_note: "百度仅返回相关名称橡树湾；2024是续销年份而非明确首次开盘年份，具体期数、库存和价格待核。" },
  { id: "guoyue-tiansong", name: "国樾天颂", developer: "北京绿州博园投资", display_name: "北京绿州博园投资·国樾天颂", district: "密云区", submarket: "密云城区", price_min_wan_sqm: 2.5, price_max_wan_sqm: 2.5, area_min_sqm: 75, area_max_sqm: 165, total_min_wan: 188, total_max_wan: 413, claimed_launch: "2026", claimed_status: "在售；来源称密云销冠", layout_claim: "来源称113㎡户型方正、客厅朝南；具体户型待核", summary: "密云城区低总价改善候选，通勤距离是主要取舍。", source_sections: ["密云区"], verification_status: "unverified", verification_note: "百度同名POI支持项目方向；开发商来自商业项目页，销冠、价格、库存和户型声明尚未完成官方复核。" },
];

const data = JSON.parse(await readFile(dataPath, "utf8"));
const poiPacket = JSON.parse(await readFile(poiPath, "utf8"));
const coordinatePacket = JSON.parse(await readFile(coordinatePath, "utf8"));
if (data.version !== "1.2.0" || data.projects.length !== 22) {
  throw new Error("expansion ingest expects canonical property dataset v1.2.0 with 22 projects");
}
const existingIds = new Set(data.projects.map((project) => project.id));
for (const project of projects) {
  if (existingIds.has(project.id)) throw new Error(`duplicate expansion id: ${project.id}`);
}

const revisions = {
  "zhaoshang-zhenyuan": { price_min_wan_sqm: 5.2, claimed_launch: "2023-10" },
  "xiyue-qingcui": { price_min_wan_sqm: 6.2, price_max_wan_sqm: 6.2, claimed_launch: "2021-12" },
  "xishan-jinmaofu": { price_max_wan_sqm: 5.5, claimed_launch: "2021-12" },
  "zijin-shuyuan": { claimed_launch: "2022-2023" },
  "shuian-yihao": { area_min_sqm: 122, total_min_wan: 490, claimed_launch: "2016-12", layout_claim: "122—199㎡大户型；具体朝向待核" },
};
const revisedExisting = data.projects.map((project) => ({ ...project, ...(revisions[project.id] || {}) }));
const byPoiId = new Map(poiRecords.map((record) => [record.id, record]));
const expandedProjects = projects.map((project) => {
  const poi = byPoiId.get(project.id);
  return {
    ...project,
    location: [39.9, 116.4],
    location_precision: poi.match_quality === "related-name" || poi.match_quality === "conflicting-address" ? "baidu-ambiguous-poi-converted-wgs84" : "baidu-poi-center-converted-wgs84",
    address: poi.address,
    location_match: poi.match_quality,
    location_source: "Baidu Maps POI",
    location_checked_at: "2026-08-08",
    baidu_uid: poi.baidu_uid,
    baidu_url: poi.url,
    baidu_bd09mc: poi.bd09mc,
    coordinate_conversion: "BD09MC → BD-09 → GCJ-02 → WGS84",
    cover_radius_m: 180,
    cover_precision: "visual-radius-not-parcel-boundary",
  };
});

const nextData = { ...data, version: "1.3.0", projects: [...revisedExisting, ...expandedProjects] };
const nextPoiPacket = { ...poiPacket, records: [...poiPacket.records, ...poiRecords] };
const nextCoordinatePacket = {
  ...coordinatePacket,
  records: [
    ...coordinatePacket.records,
    ...poiRecords.map(({ id, baidu_uid, bd09mc }) => ({ id, baidu_uid, bd09mc })),
  ],
};

if (!process.argv.includes("--write")) {
  console.log(JSON.stringify({ next_version: nextData.version, existing: 22, added: projects.length, total: nextData.projects.length, revised: Object.keys(revisions) }, null, 2));
  process.exit(0);
}
await writeFile(dataPath, `${JSON.stringify(nextData, null, 2)}\n`, "utf8");
await writeFile(poiPath, `${JSON.stringify(nextPoiPacket, null, 2)}\n`, "utf8");
await writeFile(coordinatePath, `${JSON.stringify(nextCoordinatePacket, null, 2)}\n`, "utf8");
console.log(JSON.stringify({ written: true, version: nextData.version, added: projects.length, total: nextData.projects.length, revised: Object.keys(revisions) }, null, 2));
