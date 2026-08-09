import test from "node:test";
import assert from "node:assert/strict";
import {
  cacheKeyFor,
  classifyKeeperQuestion,
  developerParts,
  stableJson,
} from "./query.mjs";

test("similar property count questions normalize to one structured query", () => {
  const first = classifyKeeperQuestion("北京城建在地图上有几个盘？", "mode=property");
  const second = classifyKeeperQuestion("地图里北京城建有多少个楼盘？", "mode=property");
  assert.deepEqual(first, second);
  assert.equal(first.text, "北京城建");
  assert.equal(first.include_joint_developments, true);
});

test("structured routing covers property lists, water kinds, and resale districts", () => {
  assert.deepEqual(
    classifyKeeperQuestion("北京城建有哪些盘？", "mode=property"),
    {
      domain: "property",
      operation: "list",
      text: "北京城建",
      fields: ["name", "display_name", "developer", "district", "submarket"],
      include_joint_developments: true,
      visible_map_only: true,
    },
  );
  assert.deepEqual(
    classifyKeeperQuestion("地图上有多少个湖泊？", "mode=water"),
    {
      domain: "water",
      operation: "count",
      text: "",
      entity_kind: "lake",
      fields: ["name", "category"],
      visible_map_only: true,
    },
  );
  assert.deepEqual(
    classifyKeeperQuestion("海淀有几个二手小区？", "mode=resale"),
    {
      domain: "resale",
      operation: "count",
      text: "海淀",
      fields: ["name", "district", "submarket"],
      visible_map_only: true,
    },
  );
});

test("freeform wiki questions stay on the generic keeper route", () => {
  assert.equal(classifyKeeperQuestion("MoonBook 和 MoonClaw 怎么分工？", "mode=property"), null);
});

test("joint developers become searchable modeled parts", () => {
  assert.deepEqual(
    developerParts("北京建工地产×北京城建地产×住总金第"),
    ["北京建工地产", "北京城建地产", "住总金第"],
  );
});

test("cache keys ignore object insertion order and include dataset fingerprint", () => {
  assert.equal(stableJson({ b: 2, a: 1 }), stableJson({ a: 1, b: 2 }));
  const one = cacheKeyFor({ fingerprint: "v1", query: { b: 2, a: 1 }, language: "zh-CN" });
  const same = cacheKeyFor({ fingerprint: "v1", query: { a: 1, b: 2 }, language: "zh-CN" });
  const changed = cacheKeyFor({ fingerprint: "v2", query: { a: 1, b: 2 }, language: "zh-CN" });
  assert.equal(one, same);
  assert.notEqual(one, changed);
});
