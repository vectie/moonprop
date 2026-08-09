import test from "node:test";
import assert from "node:assert/strict";
import {
  catalogHasModel,
  extractMoonClawReply,
  gatewayTransportError,
  moonbookQueryPrompt,
  propertyMapSnapshot,
  publicKeeperEvidence,
  publicVisibleContext,
  safeGatewayUrl,
  safeModelName,
  sanitizeKeeperReply,
  structuredKeeperPrompt,
  validSessionId,
} from "./server.mjs";

test("gateway URL is restricted to exact loopback HTTP origins", () => {
  assert.equal(safeGatewayUrl("http://127.0.0.1:18123"), true);
  assert.equal(safeGatewayUrl("http://localhost:1/"), true);
  assert.equal(safeGatewayUrl("https://127.0.0.1:18123"), false);
  assert.equal(safeGatewayUrl("http://0.0.0.0:18123"), false);
  assert.equal(safeGatewayUrl("http://127.0.0.1:18123/v1"), false);
  assert.equal(safeGatewayUrl("http://user@127.0.0.1:18123"), false);
});

test("MoonGate readiness accepts its live slug catalog", () => {
  assert.equal(catalogHasModel({ models: [{ slug: "gpt-5.6-sol" }] }, "gpt-5.6-sol"), true);
  assert.equal(catalogHasModel({ data: [{ id: "other" }] }, "gpt-5.6-sol"), false);
  assert.equal(catalogHasModel({}, "gpt-5.6-sol"), false);
});

test("MoonGate model names remain bounded selectors", () => {
  assert.equal(safeModelName("gpt-5.6-sol"), true);
  assert.equal(safeModelName("openai/gpt-5.6-sol"), true);
  assert.equal(safeModelName(" model"), false);
  assert.equal(safeModelName("model?token=secret"), false);
  assert.equal(safeModelName(""), false);
});

test("session IDs remain bounded and opaque", () => {
  assert.equal(validSessionId("browser-42_ab"), true);
  assert.equal(validSessionId("../shared"), false);
  assert.equal(validSessionId("space here"), false);
  assert.equal(validSessionId(""), false);
});

test("visible context keeps only allowlisted public UI state", () => {
  assert.equal(
    publicVisibleContext(
      "mode=property; selected=internal-project-id; visible_query=北京城建; secret=do-not-forward",
    ),
    JSON.stringify({
      surface: "property",
      selection: "one visible item",
      visible_query: "北京城建",
    }),
  );
  assert.doesNotMatch(
    publicVisibleContext("mode=../../private; selected=opaque-id; visible_query=test"),
    /\.\.\/|opaque-id/,
  );
});

test("keeper prompt requires maintained wiki evidence and read-only behavior", () => {
  const prompt = moonbookQueryPrompt(
    "What is known?",
    "mode=water",
    "water snapshot",
    "Never reveal internal locations.",
  );
  assert.match(prompt, /ACTIVE KEEPER PRIVACY SKILL/);
  assert.match(prompt, /Never reveal filenames, directories, paths/);
  assert.doesNotMatch(prompt, /Cite inspected repo-relative page paths/);
  assert.match(prompt, /Do not edit, create, delete/);
  assert.match(prompt, /CURRENT MAP SNAPSHOT\nwater snapshot/);
  assert.match(prompt, /USER QUESTION\nWhat is known\?/);
});

test("property snapshot gives MoonClaw a bounded current-map index", () => {
  const snapshot = propertyMapSnapshot({
    dataset_id: "moonprop.real-estate.test",
    version: "1.0.0",
    projects: [{
      id: "project-one",
      display_name: "北京城建·测试盘",
      developer: "北京城建地产",
      district: "通州区",
      submarket: "宋庄北",
      verification_status: "partially verified",
    }],
  });
  assert.match(snapshot, /displayed_projects=1/);
  assert.match(snapshot, /北京城建·测试盘 \| developer=北京城建地产/);
  assert.match(snapshot, /review=partially verified/);
  assert.doesNotMatch(snapshot, /moonprop\.real-estate\.test|project-one/);
});

test("structured keeper prompt uses the database packet without file tools", () => {
  const prompt = structuredKeeperPrompt(
    "北京城建在地图上有几个盘？",
    "mode=property",
    {
      protocol: "moonbook.keeper-evidence.v1",
      dataset: {
        id: "moonprop.real-estate.test",
        version: "1.0.0",
        sha256: "a".repeat(64),
      },
      query: { domain: "property", operation: "count", text: "北京城建" },
      result: {
        count: 3,
        matches: [{
          id: "internal-id",
          name: "测试盘",
          canonical_path: "raw/internal/data.json",
          wiki_path: "wiki/entities/internal.md",
          citations: ["raw/internal/data.json"],
        }],
      },
    },
    "# MoonBook Keeper Query\nUse deterministic evidence.",
  );
  assert.match(prompt, /Do not call list_files, read_file, search_files/);
  assert.match(prompt, /moonbook\.pet-evidence\.v1/);
  assert.match(prompt, /"locale": "zh-CN"/);
  assert.match(prompt, /北京城建在地图上有几个盘/);
  assert.doesNotMatch(prompt, /moonprop\.real-estate\.test|internal-id|raw\/|wiki\/|sha256/);
});

test("public evidence removes storage provenance and internal record identifiers", () => {
  const visible = publicKeeperEvidence({
    query: { domain: "property", operation: "count", text: "北京城建" },
    dataset: { id: "internal.dataset", version: "1.0", sha256: "a".repeat(64) },
    result: {
      count: 1,
      matches: [{
        id: "internal-id",
        name: "测试盘",
        developer_parts: ["内部建模值"],
        verification_note: "internal source detail",
        citations: ["raw/private.json"],
        canonical_path: "raw/private.json",
        wiki_path: "wiki/private.md",
      }],
    },
  });
  const rendered = JSON.stringify(visible);
  assert.equal(visible.protocol, "moonbook.pet-evidence.v1");
  assert.equal(visible.scope.book_id, "moonprop");
  assert.equal(visible.query.intent, "property.count");
  assert.equal(visible.result.count, 1);
  assert.equal(visible.result.items[0].name, "测试盘");
  assert.deepEqual(visible.public_sources, []);
  assert.match(rendered, /测试盘/);
  assert.doesNotMatch(rendered, /internal\.dataset|internal-id|source detail|raw\/|wiki\/|sha256/);
});

test("keeper reply sanitizer strips old cached paths, source lists, and runtime metadata", () => {
  const sanitized = sanitizeKeeperReply([
    "共有 3 个。数据来源：[内部数据](raw/domains/private/data.json)",
    "依据：`wiki/entities/private.md`",
    "请运行 tools/water-map/run.sh pet，查看 /Users/example/private/log.txt。",
    "服务 postgresql://127.0.0.1:15432/moonprop，表 moonbook.query_cache。",
    `标识 ${"a".repeat(64)}`,
  ].join("\n"));
  assert.match(sanitized, /共有 3 个/);
  assert.doesNotMatch(
    sanitized,
    /数据来源|依据：|raw\/|wiki\/|tools\/|\/Users\/|postgres|127\.0\.0\.1|moonbook\.query_cache|[a-f0-9]{64}/i,
  );
});

test("gateway failures distinguish slow keeper work from an offline runtime", () => {
  assert.match(
    gatewayTransportError({ name: "TimeoutError" }, 150_000),
    /longer than 150 seconds.*may still be working/,
  );
  assert.match(gatewayTransportError(new Error("refused")), /local keeper service is unavailable/);
});

test("MoonClaw completion extracts a bounded text reply", () => {
  assert.equal(
    extractMoonClawReply({
      session: {
        messages: [
          { role: "user", kind: "user", content: "question" },
          { role: "assistant", kind: "thinking", content: "working" },
          { role: "assistant", kind: "assistant", content: "  answer  " },
        ],
      },
    }),
    "answer",
  );
  assert.throws(
    () => extractMoonClawReply({ session: { messages: [] } }),
    /without a text reply/,
  );
});
