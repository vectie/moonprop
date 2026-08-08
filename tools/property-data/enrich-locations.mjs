#!/usr/bin/env node

import { createHash } from "node:crypto";
import { readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const toolDir = dirname(fileURLToPath(import.meta.url));
const bookRoot = resolve(toolDir, "../..");
const datasetDir = resolve(
  bookRoot,
  "raw/domains/real-estate/beijing-new-homes/v1",
);
const dataPath = resolve(datasetDir, "data.json");
const manifestPath = resolve(datasetDir, "manifest.json");
const verificationPath = resolve(datasetDir, "baidu-poi-verification.json");
const coordinatePath = resolve(datasetDir, "baidu-uid-coordinates.json");

const mcBands = [12890594.86, 8362377.87, 5591021, 3481989.83, 1678043.12, 0];
const mcToLl = [
  [1.410526172116255e-8, 0.00000898305509648872, -1.9939833816331, 200.9824383106796, -187.2403703815547, 91.6087516669843, -23.38765649603339, 2.57121317296198, -0.03801003308653, 17337981.2],
  [-7.435856389565537e-9, 0.000008983055097726239, -0.78625201886289, 96.32687599759846, -1.85204757529826, -59.36935905485877, 47.40033549296737, -16.50741931063887, 2.28786674699375, 10260144.86],
  [-3.030883460898826e-8, 0.00000898305509983578, 0.30071316287616, 59.74293618442277, 7.357984074871, -25.38371002664745, 13.45380521110908, -3.29883767235584, 0.32710905363475, 6856817.37],
  [-1.981981304930552e-8, 0.000008983055099779535, 0.03278182852591, 40.31678527705741, 0.65659298677277, -4.44255534477492, 0.85341911805263, 0.12923347998204, -0.04625736007561, 4482777.06],
  [3.09191371068437e-9, 0.000008983055096812155, 0.00006995724062, 23.10934304144901, -0.00023663490511, -0.6321817810242, -0.00663494467273, 0.03430082397953, -0.00466043876332, 2555164.4],
  [2.890871144776878e-9, 0.000008983055095805407, -3.068298e-8, 7.47137025468032, -0.00000353937994, -0.02145144861037, -0.00001234426596, 0.00010322952773, -0.00000323890364, 826088.5],
];

function bd09McToBd09([x, y]) {
  const absY = Math.abs(y);
  let factor = mcToLl[mcToLl.length - 1];
  for (let index = 0; index < mcBands.length; index += 1) {
    if (absY >= mcBands[index]) {
      factor = mcToLl[index];
      break;
    }
  }
  const lng = factor[0] + factor[1] * Math.abs(x);
  const ratio = absY / factor[9];
  let lat = factor[2];
  for (let power = 1; power <= 6; power += 1) {
    lat += factor[power + 2] * ratio ** power;
  }
  return {
    lat: y < 0 ? -lat : lat,
    lng: x < 0 ? -lng : lng,
  };
}

function bd09ToGcj02({ lat, lng }) {
  const xPi = Math.PI * 3000 / 180;
  const x = lng - 0.0065;
  const y = lat - 0.006;
  const z = Math.sqrt(x * x + y * y) - 0.00002 * Math.sin(y * xPi);
  const theta = Math.atan2(y, x) - 0.000003 * Math.cos(x * xPi);
  return { lat: z * Math.sin(theta), lng: z * Math.cos(theta) };
}

function transformLat(x, y) {
  let value = -100 + 2 * x + 3 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * Math.sqrt(Math.abs(x));
  value += (20 * Math.sin(6 * x * Math.PI) + 20 * Math.sin(2 * x * Math.PI)) * 2 / 3;
  value += (20 * Math.sin(y * Math.PI) + 40 * Math.sin(y / 3 * Math.PI)) * 2 / 3;
  value += (160 * Math.sin(y / 12 * Math.PI) + 320 * Math.sin(y * Math.PI / 30)) * 2 / 3;
  return value;
}

function transformLng(x, y) {
  let value = 300 + x + 2 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * Math.sqrt(Math.abs(x));
  value += (20 * Math.sin(6 * x * Math.PI) + 20 * Math.sin(2 * x * Math.PI)) * 2 / 3;
  value += (20 * Math.sin(x * Math.PI) + 40 * Math.sin(x / 3 * Math.PI)) * 2 / 3;
  value += (150 * Math.sin(x / 12 * Math.PI) + 300 * Math.sin(x / 30 * Math.PI)) * 2 / 3;
  return value;
}

function wgs84ToGcj02({ lat, lng }) {
  const a = 6378245;
  const ee = 0.006693421622965943;
  let dLat = transformLat(lng - 105, lat - 35);
  let dLng = transformLng(lng - 105, lat - 35);
  const radLat = lat / 180 * Math.PI;
  let magic = Math.sin(radLat);
  magic = 1 - ee * magic * magic;
  const sqrtMagic = Math.sqrt(magic);
  dLat = dLat * 180 / ((a * (1 - ee)) / (magic * sqrtMagic) * Math.PI);
  dLng = dLng * 180 / (a / sqrtMagic * Math.cos(radLat) * Math.PI);
  return { lat: lat + dLat, lng: lng + dLng };
}

function gcj02ToWgs84Exact(gcj) {
  let minLat = gcj.lat - 0.02;
  let maxLat = gcj.lat + 0.02;
  let minLng = gcj.lng - 0.02;
  let maxLng = gcj.lng + 0.02;
  let guess = gcj;
  for (let index = 0; index < 40; index += 1) {
    guess = { lat: (minLat + maxLat) / 2, lng: (minLng + maxLng) / 2 };
    const projected = wgs84ToGcj02(guess);
    const dLat = projected.lat - gcj.lat;
    const dLng = projected.lng - gcj.lng;
    if (Math.abs(dLat) < 1e-8 && Math.abs(dLng) < 1e-8) break;
    if (dLat > 0) maxLat = guess.lat; else minLat = guess.lat;
    if (dLng > 0) maxLng = guess.lng; else minLng = guess.lng;
  }
  return guess;
}

function precisionFor(matchQuality) {
  if (matchQuality === "sales-center") return "baidu-sales-center-converted-wgs84";
  if (["related-name", "conflicting-address"].includes(matchQuality)) {
    return "baidu-ambiguous-poi-converted-wgs84";
  }
  return "baidu-poi-center-converted-wgs84";
}

function round(value, places = 6) {
  return Number(value.toFixed(places));
}

const data = JSON.parse(await readFile(dataPath, "utf8"));
const manifest = JSON.parse(await readFile(manifestPath, "utf8"));
const verification = JSON.parse(await readFile(verificationPath, "utf8"));
const coordinates = JSON.parse(await readFile(coordinatePath, "utf8"));
const byId = new Map(verification.records.map((record) => [record.id, record]));
const coordinatesById = new Map(coordinates.records.map((record) => [record.id, record]));

if (byId.size !== data.projects.length || coordinatesById.size !== data.projects.length) {
  throw new Error("Baidu verification/coordinate counts must match the project count");
}

const enriched = {
  ...data,
  version: "1.4.0",
  projects: data.projects.map((project) => {
    const record = byId.get(project.id);
    const coordinate = coordinatesById.get(project.id);
    if (!record) throw new Error(`missing Baidu POI record for ${project.id}`);
    if (!coordinate || coordinate.baidu_uid !== record.baidu_uid) {
      throw new Error(`missing or mismatched Baidu UID coordinate for ${project.id}`);
    }
    const bd09 = bd09McToBd09(coordinate.bd09mc);
    const gcj02 = bd09ToGcj02(bd09);
    const wgs84 = gcj02ToWgs84Exact(gcj02);
    return {
      ...project,
      location: [round(wgs84.lat), round(wgs84.lng)],
      location_precision: precisionFor(record.match_quality),
      address: record.address,
      location_match: record.match_quality,
      location_source: "Baidu Maps POI",
      location_checked_at: verification.retrieved_at,
      baidu_uid: record.baidu_uid,
      baidu_url: record.url,
      baidu_bd09mc: coordinate.bd09mc,
      coordinate_conversion: "BD09MC → BD-09 → GCJ-02 → WGS84",
      cover_radius_m: 180,
      cover_precision: "visual-radius-not-parcel-boundary",
    };
  }),
};

const output = `${JSON.stringify(enriched, null, 2)}\n`;
const sha256 = createHash("sha256").update(output).digest("hex");
const report = {
  project_count: enriched.projects.length,
  exact_or_normalized: enriched.projects.filter((project) => ["exact-name", "normalized-name"].includes(project.location_match)).length,
  sales_centers: enriched.projects.filter((project) => project.location_match === "sales-center").length,
  ambiguous: enriched.projects.filter((project) => ["related-name", "conflicting-address"].includes(project.location_match)).length,
  sha256,
  sample: enriched.projects.slice(0, 2).map(({ id, name, location, address, location_precision }) => ({ id, name, location, address, location_precision })),
};

if (process.argv.includes("--write")) {
  await writeFile(dataPath, output, "utf8");
  const nextManifest = {
    ...manifest,
    version: "1.4.0",
    sha256,
    location_precision: "per-record Baidu POI-derived WGS84",
    location_source: "Baidu selected UID result coordinate",
    location_source_files: [
      "raw/domains/real-estate/beijing-new-homes/v1/baidu-poi-verification.json",
      "raw/domains/real-estate/beijing-new-homes/v1/baidu-uid-coordinates.json"
    ],
    coordinate_conversion: "BD09MC → BD-09 → GCJ-02 → WGS84",
    cover_precision: "visual-radius-not-parcel-boundary",
    entity_counts: { projects: enriched.projects.length },
  };
  await writeFile(manifestPath, `${JSON.stringify(nextManifest, null, 2)}\n`, "utf8");
  report.written = true;
}

console.log(JSON.stringify(report, null, 2));
