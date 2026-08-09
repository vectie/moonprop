import test from "node:test";
import assert from "node:assert/strict";
import {
  cacheKeyFor,
  developerParts,
  stableJson,
} from "./query.mjs";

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
