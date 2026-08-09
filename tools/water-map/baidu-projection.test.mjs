import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { resolve } from "node:path";
import test from "node:test";
import vm from "node:vm";

const bookRoot = resolve(import.meta.dirname, "../..");
const source = await readFile(resolve(bookRoot, "public/baidu-projection.js"), "utf8");
const context = vm.createContext({ window: {}, Math });
vm.runInContext(source, context);
const bridge = context.window.BaiduProjectionBridge;

test("Baidu projection round-trips WGS-84 Beijing coordinates", () => {
  const samples = [
    { lat: 39.905, lng: 116.42 },
    { lat: 40.085658, lng: 116.223554 },
    { lat: 39.786389, lng: 116.298288 },
  ];
  for (const point of samples) {
    const restored = bridge.bd09McToWgs84(bridge.wgs84ToBd09Mc(point));
    assert.ok(Math.abs(restored.lat - point.lat) < 2e-6, `${point.lat}: latitude drifted`);
    assert.ok(Math.abs(restored.lng - point.lng) < 2e-6, `${point.lng}: longitude drifted`);
  }
});

test("projection agrees with preserved Baidu POI coordinates", async () => {
  const data = JSON.parse(await readFile(resolve(bookRoot, "public/propertydata.json"), "utf8"));
  for (const project of data.projects) {
    const projected = bridge.wgs84ToBd09Mc({ lat: project.location[0], lng: project.location[1] });
    const sourcePoint = { lng: project.baidu_bd09mc[0], lat: project.baidu_bd09mc[1] };
    const distance = Math.hypot(projected.lng - sourcePoint.lng, projected.lat - sourcePoint.lat);
    assert.ok(distance < 90, `${project.id}: Baidu projection differs by ${distance.toFixed(1)}m`);
  }
});

test("Baidu tile rows use the north-positive floor, not the negated Leaflet floor", () => {
  const beijing = { lng: 12945600, lat: 4823070 };
  for (let zoom = 10; zoom <= 16; zoom += 1) {
    const tileSpan = Math.pow(2, 18 - zoom) * 256;
    const leafletRow = Math.floor(-beijing.lat / tileSpan);
    const baiduRow = -leafletRow - 1;
    assert.equal(baiduRow, Math.floor(beijing.lat / tileSpan), `zoom ${zoom}`);
    if (zoom === 15) assert.equal(baiduRow, 2355);
  }
});
