#!/usr/bin/env node

import { createHash } from "node:crypto";
import { copyFile, mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolDir = dirname(fileURLToPath(import.meta.url));
const bookRoot = resolve(toolDir, "../..");
const canonicalPath = resolve(
  bookRoot,
  "raw/domains/real-estate/beijing-new-homes/v1/data.json",
);
const manifestPath = resolve(
  bookRoot,
  "raw/domains/real-estate/beijing-new-homes/v1/manifest.json",
);
const publicPath = resolve(bookRoot, "public/propertydata.json");
const entityRoot = resolve(bookRoot, "wiki/entities/property");
const generatedMarker = "<!-- generated: moonprop-property-data-tool -->";
const materializedAt = "2026-08-08";
const allowedStatuses = new Set([
  "partially-verified",
  "unverified",
  "conflicted",
]);

async function loadJson(path) {
  return JSON.parse(await readFile(path, "utf8"));
}

function digest(text) {
  return createHash("sha256").update(text).digest("hex");
}

function validationReport(data) {
  const errors = [];
  if (data.dataset_id !== "moonprop.real-estate.beijing-new-homes") {
    errors.push("unexpected dataset_id");
  }
  if (data.version !== "1.4.0") errors.push("unexpected version");
  if (!Array.isArray(data.projects)) {
    return { valid: false, errors: [...errors, "projects must be an array"] };
  }
  const ids = new Set();
  const names = new Set();
  for (const project of data.projects) {
    if (!/^[a-z0-9-]+$/.test(project.id ?? "")) {
      errors.push(`unsafe or missing project id: ${project.id ?? "<missing>"}`);
    }
    if (ids.has(project.id)) errors.push(`duplicate project id: ${project.id}`);
    if (names.has(project.name)) errors.push(`duplicate project name: ${project.name}`);
    ids.add(project.id);
    names.add(project.name);
    if (!project.developer || !project.display_name) {
      errors.push(`${project.id}: missing developer/display name`);
    }
    for (const [minKey, maxKey] of [
      ["price_min_wan_sqm", "price_max_wan_sqm"],
      ["area_min_sqm", "area_max_sqm"],
      ["total_min_wan", "total_max_wan"],
    ]) {
      if (!Number.isFinite(project[minKey]) || !Number.isFinite(project[maxKey])) {
        errors.push(`${project.id}: invalid ${minKey}/${maxKey}`);
      } else if (project[minKey] > project[maxKey]) {
        errors.push(`${project.id}: ${minKey} exceeds ${maxKey}`);
      }
    }
    if (
      !Array.isArray(project.location) ||
      project.location.length !== 2 ||
      !project.location.every(Number.isFinite) ||
      project.location[0] < 39.4 ||
      project.location[0] > 41.1 ||
      project.location[1] < 115.4 ||
      project.location[1] > 117.6
    ) {
      errors.push(`${project.id}: invalid Beijing location`);
    }
    if (!/^baidu-(poi-center|sales-center|ambiguous-poi)-converted-wgs84$/.test(project.location_precision ?? "")) {
      errors.push(`${project.id}: location precision must be an explicit Baidu-derived class`);
    }
    if (!project.address || project.location_source !== "Baidu Maps POI") {
      errors.push(`${project.id}: missing Baidu POI address/source`);
    }
    if (!/^[a-f0-9]{24}$/.test(project.baidu_uid ?? "")) {
      errors.push(`${project.id}: invalid Baidu UID`);
    }
    if (!Array.isArray(project.baidu_bd09mc) || project.baidu_bd09mc.length !== 2 || !project.baidu_bd09mc.every(Number.isFinite)) {
      errors.push(`${project.id}: invalid source BD09MC coordinate`);
    }
    if (project.cover_precision !== "visual-radius-not-parcel-boundary" || !Number.isInteger(project.cover_radius_m)) {
      errors.push(`${project.id}: invalid visual cover boundary`);
    }
    if (!allowedStatuses.has(project.verification_status)) {
      errors.push(`${project.id}: invalid verification status`);
    }
    if (!project.dossier || project.dossier.format_version !== "1.0") {
      errors.push(`${project.id}: missing versioned property dossier`);
    }
  }
  const statuses = Object.fromEntries(
    [...allowedStatuses].map((status) => [
      status,
      data.projects.filter((project) => project.verification_status === status).length,
    ]),
  );
  return {
    valid: errors.length === 0,
    errors,
    project_count: data.projects.length,
    district_count: new Set(data.projects.map((project) => project.district)).size,
    status_counts: statuses,
    default_filter_matches: data.projects.filter(
      (project) => project.area_max_sqm >= 100 && project.total_min_wan <= 1000,
    ).length,
    baidu_poi_count: data.projects.filter(
      (project) => project.location_source === "Baidu Maps POI",
    ).length,
    ambiguous_location_count: data.projects.filter(
      (project) => ["conflicting-address", "related-name"].includes(project.location_match),
    ).length,
  };
}

function metadataValue(value) {
  return String(value)
    .replaceAll("\\", "\\\\")
    .replaceAll('"', '\\"')
    .replaceAll("\n", " ");
}

function metadata(title, summary, tags) {
  return `---
moonbook_type: entity
title: "${metadataValue(title)}"
summary: "${metadataValue(summary)}"
review_status: pending-review
source_quality: attributed-claims
tags: [${tags.join(", ")}]
updated_at: ${materializedAt}
---

`;
}

function statusLabel(status) {
  return {
    "partially-verified": "partially verified",
    unverified: "unverified",
    conflicted: "conflicted",
  }[status] ?? status;
}

function dossierFacts(title, facts) {
  return `## ${title}\n\n${facts.map((item) => `- ${item.label}: ${item.value} _[${item.evidence}]_`).join("\n")}`;
}

function dossierNotes(title, notes) {
  return `## ${title}\n\n${notes.map((item) => `- ${item}`).join("\n")}`;
}

function projectPage(project) {
  const sourceSections = project.source_sections.join(", ");
  return `${metadata(
    project.name,
    `${project.district} ${project.submarket} candidate with a structured review-gated dossier from dataset version 1.4.0`,
    ["entity", "real-estate", "new-home"],
  )}${generatedMarker}
# ${project.name}

- Project ID: \`${project.id}\`
- Developer: ${project.developer}
- Display name: ${project.display_name}
- Normalized district: ${project.district}
- Submarket: ${project.submarket}
- Source table section(s): ${sourceSections}
- Evidence status: **${statusLabel(project.verification_status)}**
- Snapshot date: 2026-08-08

## Submitted market claims

- Unit price: ${project.price_min_wan_sqm}—${project.price_max_wan_sqm} 万元/㎡
- Area range: ${project.area_min_sqm}—${project.area_max_sqm}㎡
- Total-price range: ${project.total_min_wan}—${project.total_max_wan}万元
- Claimed launch: ${project.claimed_launch}
- Claimed availability: ${project.claimed_status}
- Layout claim: ${project.layout_claim}

${project.summary}

## Research dossier overview

${project.dossier.overview}

${dossierFacts("Project facts", project.dossier.project_facts)}

${dossierFacts("Land and planning", project.dossier.land_planning)}

${dossierFacts("Location and access", project.dossier.location_access)}

${dossierFacts("Product and floorplans", project.dossier.product)}

## Timeline

${project.dossier.timeline.map((item) => `- ${item.date} — **${item.event}**: ${item.detail} _[${item.evidence}]_`).join("\n")}

${dossierNotes("Initial observations", project.dossier.strengths)}

${dossierNotes("Risks and unresolved claims", project.dossier.risks)}

${dossierNotes("Next verification steps", project.dossier.next_checks)}

## Verification state

${project.verification_note}

The market figures above are attributed claims, not a live offer. Confirm the
project, permit, building, legal unit status, price, orientation, and contract
terms before making a purchase decision.

## Map location

- Stored point: ${project.location[0]}, ${project.location[1]}
- Baidu result: ${project.address}
- Baidu UID: \`${project.baidu_uid}\`
- Match quality: ${project.location_match}
- Precision: ${project.location_precision}
- Conversion: ${project.coordinate_conversion}
- Glass cover: ${project.cover_radius_m}m visual radius, not a cadastral parcel boundary
- Distance/recommendation use: POI point may support orientation only; parcel, entrance, and route-distance use remain review-gated

## Provenance

- [Maintained dataset source page](../../sources/beijing-new-home-candidate-dataset.md)
- Canonical record: \`raw/domains/real-estate/beijing-new-homes/v1/data.json\`
- Dataset version: \`1.4.0\`
`;
}

async function safeGeneratedWrite(path, content) {
  try {
    const existing = await readFile(path, "utf8");
    if (!existing.includes(generatedMarker)) {
      throw new Error(`refusing to overwrite maintained page: ${path}`);
    }
  } catch (error) {
    if (error.code !== "ENOENT") throw error;
  }
  await writeFile(path, content, "utf8");
}

async function materialize(data) {
  await mkdir(entityRoot, { recursive: true });
  for (const project of data.projects) {
    await safeGeneratedWrite(
      resolve(entityRoot, `${project.id}.md`),
      projectPage(project),
    );
  }
  const districts = new Map();
  for (const project of data.projects) {
    if (!districts.has(project.district)) districts.set(project.district, []);
    districts.get(project.district).push(project);
  }
  const sections = [...districts.entries()]
    .map(([district, projects]) => {
      const links = projects
        .map(
          (project) =>
            `- [${project.name}](./${project.id}.md) — ${project.submarket}; ${statusLabel(project.verification_status)}`,
        )
        .join("\n");
      return `## ${district}\n\n${links}`;
    })
    .join("\n\n");
  await safeGeneratedWrite(
    resolve(entityRoot, "index.md"),
    `${metadata(
      "Property candidates",
      `Catalog of ${data.projects.length} review-gated Beijing new-home candidates from the 2026-08-08 submitted snapshots`,
      ["entity", "real-estate", "index"],
    )}${generatedMarker}
# Property candidates

Generated from dataset version \`1.4.0\`. These are candidates, not live
recommendations. Range matches do not prove that a qualifying unit remains.

${sections}
`,
  );
  return {
    written_entity_pages: data.projects.length,
    index: "wiki/entities/property/index.md",
  };
}

async function main() {
  const command = process.argv[2] ?? "summary";
  const canonicalText = await readFile(canonicalPath, "utf8");
  const data = JSON.parse(canonicalText);
  const manifest = await loadJson(manifestPath);
  const report = validationReport(data);
  const canonicalSha = digest(canonicalText);
  report.canonical_sha256 = canonicalSha;
  report.manifest_sha256_matches = canonicalSha === manifest.sha256;
  try {
    report.app_projection_in_sync =
      digest(await readFile(publicPath, "utf8")) === canonicalSha;
  } catch {
    report.app_projection_in_sync = false;
  }

  if (command === "validate") {
    console.log(JSON.stringify(report, null, 2));
    if (!report.valid || !report.manifest_sha256_matches) process.exitCode = 1;
    return;
  }
  if (command === "summary") {
    console.log(JSON.stringify({
      dataset_id: manifest.dataset_id,
      version: manifest.version,
      review_status: manifest.review_status,
      ...report,
    }, null, 2));
    return;
  }
  if (command === "query") {
    const original = process.argv.slice(3).join(" ");
    const needle = original.toLocaleLowerCase();
    if (!needle) throw new Error("query requires a project, district, or submarket");
    const matches = data.projects.filter((project) =>
      [project.id, project.name, project.district, project.submarket]
        .some((value) => value.toLocaleLowerCase().includes(needle)),
    );
    console.log(JSON.stringify({ query: original, matches }, null, 2));
    return;
  }
  if (command === "sync-app") {
    if (!report.valid || !report.manifest_sha256_matches) {
      throw new Error("canonical property dataset is invalid or does not match its manifest");
    }
    await copyFile(canonicalPath, publicPath);
    console.log(JSON.stringify({
      synced: true,
      from: "raw/domains/real-estate/beijing-new-homes/v1/data.json",
      to: "public/propertydata.json",
      sha256: canonicalSha,
    }, null, 2));
    return;
  }
  if (command === "materialize") {
    if (!report.valid || !report.manifest_sha256_matches) {
      throw new Error("canonical property dataset is invalid or does not match its manifest");
    }
    console.log(JSON.stringify(await materialize(data), null, 2));
    return;
  }
  throw new Error(`unknown command: ${command}`);
}

main().catch((error) => {
  console.error(error.message);
  process.exitCode = 1;
});
