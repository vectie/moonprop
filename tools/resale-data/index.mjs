#!/usr/bin/env node

import { createHash } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolDir = dirname(fileURLToPath(import.meta.url));
const bookRoot = resolve(toolDir, "../..");
const datasetDir = resolve(bookRoot, "raw/domains/real-estate/beijing-resale-communities/v1");
const dataPath = resolve(datasetDir, "data.json");
const locationsPath = resolve(datasetDir, "map-locations.json");
const manifestPath = resolve(datasetDir, "manifest.json");
const publicPath = resolve(bookRoot, "public/resaledata.json");

async function json(path) {
  return JSON.parse(await readFile(path, "utf8"));
}

function digest(text) {
  return createHash("sha256").update(text).digest("hex");
}

function report(data, locations) {
  const errors = [];
  const byId = new Map(locations.locations.map((item) => [item.id, item]));
  const ids = new Set();
  for (const community of data.communities ?? []) {
    if (ids.has(community.id)) errors.push(`duplicate community: ${community.id}`);
    ids.add(community.id);
    if (!community.qualifying_completion_years?.every((year) => year >= 2016)) {
      errors.push(`${community.id}: qualifying year before 2016`);
    }
    if (!community.excluded_completion_years?.every((year) => year < 2016)) {
      errors.push(`${community.id}: excluded year is not before 2016`);
    }
    const location = byId.get(community.id);
    if (!location) {
      errors.push(`${community.id}: missing map location`);
    } else if (
      !Array.isArray(location.location) ||
      location.location.length !== 2 ||
      !location.location.every(Number.isFinite) ||
      location.location[0] < 39.4 || location.location[0] > 41.1 ||
      location.location[1] < 115.4 || location.location[1] > 117.6
    ) {
      errors.push(`${community.id}: invalid Beijing map location`);
    }
  }
  for (const id of byId.keys()) {
    if (!ids.has(id)) errors.push(`${id}: orphan map location`);
  }
  return {
    valid: errors.length === 0,
    errors,
    community_count: ids.size,
    mapped_count: byId.size,
    approximate_count: locations.locations.filter((item) => !["community-poi", "community-area-centroid", "address-point"].includes(item.location_precision)).length,
  };
}

async function validate() {
  const result = report(await json(dataPath), await json(locationsPath));
  console.log(JSON.stringify(result, null, 2));
  if (!result.valid) process.exitCode = 1;
}

async function enrich() {
  const data = await json(dataPath);
  const locations = await json(locationsPath);
  const result = report(data, locations);
  if (!result.valid) throw new Error(result.errors.join("\n"));
  const byId = new Map(locations.locations.map((item) => [item.id, item]));
  data.communities = data.communities.map((community) => ({
    ...community,
    ...byId.get(community.id),
    location_checked_at: locations.captured_at,
    coordinate_system: locations.coordinate_system,
  }));
  const raw = `${JSON.stringify(data, null, 2)}\n`;
  await writeFile(dataPath, raw, "utf8");
  const manifest = await json(manifestPath);
  manifest.sha256 = digest(raw);
  manifest.application_projections = ["public/resaledata.json"];
  manifest.location_coverage = {
    mapped_communities: result.mapped_count,
    approximate_points: result.approximate_count,
    coordinate_system: locations.coordinate_system,
    boundary: locations.use_boundary,
  };
  await writeFile(manifestPath, `${JSON.stringify(manifest, null, 2)}\n`, "utf8");
  console.log(JSON.stringify({ enriched: result.mapped_count, sha256: manifest.sha256 }, null, 2));
}

async function syncApp() {
  const data = await json(dataPath);
  const locations = await json(locationsPath);
  const result = report(data, locations);
  if (!result.valid) throw new Error(result.errors.join("\n"));
  if (!data.communities.every((community) => Array.isArray(community.location))) {
    throw new Error("canonical data is not enriched; run enrich first");
  }
  const projection = {
    ...data,
    communities: data.communities.map((community) => ({
      ...community,
      address: community.address ?? "",
    })),
  };
  await writeFile(publicPath, `${JSON.stringify(projection, null, 2)}\n`, "utf8");
  console.log(JSON.stringify({ projection: "public/resaledata.json", communities: data.communities.length }, null, 2));
}

const command = process.argv[2] ?? "validate";
if (command === "validate") await validate();
else if (command === "enrich") await enrich();
else if (command === "sync-app") await syncApp();
else throw new Error(`unknown command: ${command}`);
