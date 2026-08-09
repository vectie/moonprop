import test from "node:test";
import assert from "node:assert/strict";
import {
  catalogToolPrompt,
  parseCatalogToolDecision,
  queryFromCatalogToolDecision,
} from "./catalog_tool.mjs";

test("AI catalog tool accepts a whole-system resale count without inventing a search term", () => {
  const decision = parseCatalogToolDecision(JSON.stringify({
    tool: "moonprop_catalog_query",
    arguments: {
      domain: "resale",
      operation: "count",
      scope: "catalog",
      search_text: "",
      district: "",
      submarket: "",
      developer: "",
      entity_kind: "",
    },
  }));
  assert.deepEqual(queryFromCatalogToolDecision(decision), {
    domain: "resale",
    operation: "count",
    text: "",
    district: undefined,
    submarket: undefined,
    developer: undefined,
    entity_kind: undefined,
    visible_map_only: false,
  });
});

test("AI catalog tool preserves typed semantic filters and explicit map scope", () => {
  const decision = parseCatalogToolDecision(`\`\`\`json
    {"tool":"moonprop_catalog_query","arguments":{"domain":"property","operation":"list","scope":"map","search_text":"","district":"海淀","submarket":"西北旺","developer":"北京城建","entity_kind":""}}
  \`\`\``);
  assert.deepEqual(queryFromCatalogToolDecision(decision), {
    domain: "property",
    operation: "list",
    text: "",
    district: "海淀",
    submarket: "西北旺",
    developer: "北京城建",
    entity_kind: undefined,
    visible_map_only: true,
  });
});

test("AI router can choose maintained knowledge without choosing files", () => {
  assert.deepEqual(
    parseCatalogToolDecision('{"tool":"moonbook_maintained_answer","arguments":{}}'),
    { tool: "moonbook_maintained_answer", arguments: {} },
  );
  const prompt = catalogToolPrompt("MoonBook 和 MoonClaw 怎么分工？", '{"surface":"property"}');
  assert.match(prompt, /Understand the user's full natural-language meaning/);
  assert.match(prompt, /moonprop_catalog_query/);
  assert.match(prompt, /moonbook_maintained_answer/);
  assert.match(prompt, /系统里有多少二手盘/);
  assert.doesNotMatch(prompt, /classifyKeeperQuestion|regex|关键词/);
});

test("AI tool-call validator rejects capability expansion and incompatible filters", () => {
  assert.throws(
    () => parseCatalogToolDecision('{"tool":"run_sql","arguments":{"sql":"SELECT 1"}}'),
    /unavailable tool/,
  );
  assert.throws(
    () => parseCatalogToolDecision(JSON.stringify({
      tool: "moonprop_catalog_query",
      arguments: {
        domain: "resale", operation: "count", scope: "catalog", search_text: "",
        district: "", submarket: "", developer: "某开发商", entity_kind: "",
      },
    })),
    /developer filter is only valid/,
  );
  assert.throws(
    () => parseCatalogToolDecision(JSON.stringify({
      tool: "moonprop_catalog_query",
      arguments: {
        domain: "resale", operation: "count", scope: "catalog", search_text: "",
        district: "", submarket: "", developer: "", entity_kind: "", sql: "SELECT 1",
      },
    })),
    /unsupported arguments/,
  );
});
