#!/usr/bin/env node

import { createHash } from "node:crypto";
import { copyFile, mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolDir = dirname(fileURLToPath(import.meta.url));
const bookRoot = resolve(toolDir, "../..");
const canonicalPath = resolve(
  bookRoot,
  "raw/domains/water/beijing-sixth-ring/v1/data.json",
);
const manifestPath = resolve(
  bookRoot,
  "raw/domains/water/beijing-sixth-ring/v1/manifest.json",
);
const publicPath = resolve(bookRoot, "public/waterdata.json");
const entityRoot = resolve(bookRoot, "wiki/entities/water");
const generatedMarker = "<!-- generated: moonprop-water-data-tool -->";
const materializedAt = "2026-08-08";

async function loadJson(path) {
  return JSON.parse(await readFile(path, "utf8"));
}

function digest(text) {
  return createHash("sha256").update(text).digest("hex");
}

function entities(data) {
  return [...data.systems, ...data.lakes];
}

function geometryPointCount(entity) {
  return (entity.paths ?? entity.polys ?? []).reduce(
    (count, part) => count + part.length,
    0,
  );
}

function validateCoordinate(point, label, errors, allowEmpty = false) {
  if (allowEmpty && Array.isArray(point) && point.length === 0) return;
  if (
    !Array.isArray(point) ||
    point.length !== 2 ||
    !point.every(Number.isFinite)
  ) {
    errors.push(`${label}: expected [latitude, longitude]`);
  }
}

function validationReport(data) {
  const errors = [];
  if (!Array.isArray(data.systems)) errors.push("systems must be an array");
  if (!Array.isArray(data.lakes)) errors.push("lakes must be an array");
  if (!data.categories || Array.isArray(data.categories)) {
    errors.push("categories must be an object");
  }
  if (errors.length > 0) return { valid: false, errors };

  const all = entities(data);
  const ids = new Set();
  for (const entity of all) {
    if (!/^[A-Za-z0-9_-]+$/.test(entity.id ?? "")) {
      errors.push(`unsafe or missing entity id: ${entity.id ?? "<missing>"}`);
    }
    if (ids.has(entity.id)) errors.push(`duplicate entity id: ${entity.id}`);
    ids.add(entity.id);
  }

  for (const entity of all) {
    for (const inflow of entity.inflows ?? []) {
      if (!ids.has(inflow)) {
        errors.push(`${entity.id}: missing inflow reference ${inflow}`);
      }
    }
    for (const [partIndex, part] of (
      entity.paths ?? entity.polys ?? []
    ).entries()) {
      if (!Array.isArray(part) || part.length < 2) {
        errors.push(`${entity.id}: geometry part ${partIndex} is too short`);
        continue;
      }
      for (const [pointIndex, point] of part.entries()) {
        validateCoordinate(
          point,
          `${entity.id}: geometry ${partIndex}/${pointIndex}`,
          errors,
        );
      }
    }
    validateCoordinate(entity.label, `${entity.id}: label`, errors);
    for (const [kind, marks] of [
      ["source", entity.sources ?? []],
      ["recharge", entity.recharges ?? []],
    ]) {
      for (const mark of marks) {
        validateCoordinate(
          mark.loc,
          `${entity.id}: ${kind} ${mark.name}`,
          errors,
          true,
        );
      }
    }
  }

  const visiting = new Set();
  const visited = new Set();
  const byId = new Map(all.map((entity) => [entity.id, entity]));
  function visit(id, path) {
    if (visiting.has(id)) {
      errors.push(`inflow cycle: ${[...path, id].join(" -> ")}`);
      return;
    }
    if (visited.has(id)) return;
    visiting.add(id);
    for (const inflow of byId.get(id)?.inflows ?? []) {
      visit(inflow, [...path, id]);
    }
    visiting.delete(id);
    visited.add(id);
  }
  for (const id of ids) visit(id, []);

  return {
    valid: errors.length === 0,
    errors,
    entity_count: all.length,
    system_count: data.systems.length,
    lake_count: data.lakes.length,
    geometry_point_count: all.reduce(
      (count, entity) => count + geometryPointCount(entity),
      0,
    ),
    approximate_count: all.filter((entity) => entity.approx).length,
    unlocated_mark_count: all.reduce(
      (count, entity) =>
        count +
        [...(entity.sources ?? []), ...(entity.recharges ?? [])].filter(
          (mark) => mark.loc.length === 0,
        ).length,
      0,
    ),
  };
}

function downstreamIds(data, id) {
  return entities(data)
    .filter((entity) => (entity.inflows ?? []).includes(id))
    .map((entity) => entity.id);
}

function upstreamIds(data, id) {
  const byId = new Map(entities(data).map((entity) => [entity.id, entity]));
  const seen = new Set();
  const stack = [id];
  while (stack.length > 0) {
    const current = stack.pop();
    if (seen.has(current)) continue;
    seen.add(current);
    for (const inflow of byId.get(current)?.inflows ?? []) stack.push(inflow);
  }
  return [...seen];
}

function markdownText(value) {
  return String(value ?? "").replaceAll("\r", "").trim();
}

function metadataValue(value) {
  return String(value)
    .replaceAll("\\", "\\\\")
    .replaceAll('"', '\\"')
    .replaceAll("\n", " ");
}

function metadataBlock(type, title, summary, tags) {
  return `---
moonbook_type: ${type}
title: "${metadataValue(title)}"
summary: "${metadataValue(summary)}"
review_status: pending-review
source_quality: not-source
tags: [${tags.join(", ")}]
updated_at: ${materializedAt}
---

`;
}

function markLines(marks) {
  if (!marks || marks.length === 0) return "- None recorded.\n";
  return marks
    .map((mark) => {
      const location = mark.loc.length === 2
        ? ` (${mark.loc[0]}, ${mark.loc[1]})`
        : " (location not recorded)";
      const qualifiers = [
        mark.external ? "outside Sixth Ring" : "",
        mark.virt ? "illustrative location" : "",
      ].filter(Boolean);
      const suffix = qualifiers.length > 0 ? ` — ${qualifiers.join(", ")}` : "";
      const note = mark.note ? `: ${markdownText(mark.note)}` : "";
      return `- **${markdownText(mark.name)}**${location}${suffix}${note}`;
    })
    .join("\n") + "\n";
}

function entityPage(data, entity) {
  const byId = new Map(entities(data).map((item) => [item.id, item]));
  const inflows = (entity.inflows ?? []).map(
    (id) => `- [${markdownText(byId.get(id)?.name ?? id)}](./${id}.md)`,
  );
  const downstream = downstreamIds(data, entity.id).map(
    (id) => `- [${markdownText(byId.get(id)?.name ?? id)}](./${id}.md)`,
  );
  const type = entity.paths ? "water system" : "lake";
  const metadata = metadataBlock(
    "entity",
    entity.name,
    `${type} ${entity.id} from moonprop.water.beijing-sixth-ring version 1.0.0`,
    ["entity", "water"],
  );
  return `${metadata}${generatedMarker}
# ${markdownText(entity.name)}

- Dataset entity ID: \`${entity.id}\`
- Entity type: ${type}
- Category: \`${entity.cat}\`
- Review posture: source-preserved; claim-level provenance pending
- Approximate: ${entity.approx ? "yes" : "no"}

## Description

${markdownText(entity.desc)}

## Network relationships

### Inflows

${inflows.length > 0 ? inflows.join("\n") : "- None recorded."}

### Direct downstream entities

${downstream.length > 0 ? downstream.join("\n") : "- None recorded in this dataset."}

### Declared outflow

${markdownText(entity.outflow)}

## Sources

${markLines(entity.sources)}
## Recharge points

${markLines(entity.recharges)}
## Geometry

- Geometry parts: ${(entity.paths ?? entity.polys ?? []).length}
- Geometry points: ${geometryPointCount(entity)}
${entity.paths ? `- Declared map length: ${entity.km} km\n` : ""}
## Notes

${entity.notes ? markdownText(entity.notes) : "No additional notes recorded."}

## Provenance

- [Maintained dataset source page](../../sources/beijing-sixth-ring-water-dataset.md)
- Canonical record: \`raw/domains/water/beijing-sixth-ring/v1/data.json\`
- Dataset version: \`1.0.0\`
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
  for (const entity of entities(data)) {
    await safeGeneratedWrite(
      resolve(entityRoot, `${entity.id}.md`),
      entityPage(data, entity),
    );
  }
  const groups = new Map();
  for (const entity of entities(data)) {
    const group = entity.paths ? entity.cat : "lake";
    if (!groups.has(group)) groups.set(group, []);
    groups.get(group).push(entity);
  }
  const categoryNames = {
    trunk: "Trunk rivers",
    river: "Tributaries and rivers",
    canal: "Canals",
    moat: "Moats and historic waterways",
    moat2: "Covered waterways",
    ext: "External illustrative connections",
    lake: "Lakes",
  };
  const sections = [...groups.entries()]
    .map(([category, items]) => {
      const links = items
        .map((entity) => `- [${entity.name}](./${entity.id}.md)`)
        .join("\n");
      return `## ${categoryNames[category] ?? category}\n\n${links}`;
    })
    .join("\n\n");
  await safeGeneratedWrite(
    resolve(entityRoot, "index.md"),
    `${metadataBlock(
      "entity",
      "Water entities",
      "Catalog of 39 water systems and 16 lakes in the preserved Beijing Sixth Ring dataset",
      ["entity", "water", "index"],
    )}${generatedMarker}\n# Water entities\n\nGenerated from dataset version \`1.0.0\`.\n\n${sections}\n`,
  );
  return { written_entity_pages: entities(data).length, index: "wiki/entities/water/index.md" };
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
    const needle = (process.argv.slice(3).join(" ") || "").toLocaleLowerCase();
    if (!needle) throw new Error("query requires an entity ID or name");
    const matches = entities(data).filter(
      (entity) =>
        entity.id.toLocaleLowerCase().includes(needle) ||
        entity.name.toLocaleLowerCase().includes(needle),
    );
    console.log(JSON.stringify({
      query: process.argv.slice(3).join(" "),
      matches: matches.map((entity) => ({
        ...entity,
        upstream_entity_ids: upstreamIds(data, entity.id),
        downstream_entity_ids: downstreamIds(data, entity.id),
      })),
    }, null, 2));
    return;
  }
  if (command === "sync-app") {
    if (!report.valid || !report.manifest_sha256_matches) {
      throw new Error("canonical dataset is invalid or does not match its manifest");
    }
    await copyFile(canonicalPath, publicPath);
    console.log(JSON.stringify({
      synced: true,
      from: "raw/domains/water/beijing-sixth-ring/v1/data.json",
      to: "public/waterdata.json",
      sha256: canonicalSha,
    }, null, 2));
    return;
  }
  if (command === "materialize") {
    if (!report.valid || !report.manifest_sha256_matches) {
      throw new Error("canonical dataset is invalid or does not match its manifest");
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
