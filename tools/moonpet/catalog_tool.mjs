const catalogDomains = new Set(["property", "resale", "water"]);
const catalogOperations = new Set(["count", "list"]);
const catalogScopes = new Set(["catalog", "map"]);
const entityKinds = new Set(["lake", "system"]);
const maxFilterLength = 80;

export const catalogToolContractVersion = "moonprop-catalog-query.v1";

function plainObject(value) {
  return value !== null && typeof value === "object" &&
    !Array.isArray(value) && Object.getPrototypeOf(value) === Object.prototype;
}

function exactKeys(value, allowed) {
  return Object.keys(value).every((key) => allowed.has(key));
}

function boundedText(value, label, { optional = true } = {}) {
  if (value === undefined || value === null) {
    if (optional) return "";
    throw new Error(`AI tool call is missing ${label}`);
  }
  if (typeof value !== "string") throw new Error(`AI tool call has invalid ${label}`);
  const text = value.replace(/[\u0000-\u001f\u007f]/gu, " ").trim();
  if (text.length > maxFilterLength) throw new Error(`AI tool call ${label} is too long`);
  return text;
}

function extractJsonObject(value) {
  let text = String(value || "").trim();
  const fence = text.match(/^```(?:json)?\s*([\s\S]*?)\s*```$/iu);
  if (fence) text = fence[1].trim();
  try {
    return JSON.parse(text);
  } catch {
    const start = text.indexOf("{");
    const end = text.lastIndexOf("}");
    if (start >= 0 && end > start) return JSON.parse(text.slice(start, end + 1));
    throw new Error("AI did not return a JSON tool call");
  }
}

export function parseCatalogToolDecision(value) {
  const call = extractJsonObject(value);
  if (!plainObject(call) || !exactKeys(call, new Set(["tool", "arguments"]))) {
    throw new Error("AI returned an invalid tool-call envelope");
  }
  if (call.tool === "moonbook_maintained_answer") {
    if (call.arguments !== undefined &&
        (!plainObject(call.arguments) || Object.keys(call.arguments).length > 0)) {
      throw new Error("AI returned invalid maintained-answer arguments");
    }
    return { tool: "moonbook_maintained_answer", arguments: {} };
  }
  if (call.tool !== "moonprop_catalog_query" || !plainObject(call.arguments)) {
    throw new Error("AI selected an unavailable tool");
  }

  const args = call.arguments;
  const allowed = new Set([
    "domain", "operation", "scope", "search_text", "district", "submarket",
    "developer", "entity_kind",
  ]);
  if (!exactKeys(args, allowed)) throw new Error("AI tool call contains unsupported arguments");
  if (!catalogDomains.has(args.domain)) throw new Error("AI tool call has invalid domain");
  if (!catalogOperations.has(args.operation)) throw new Error("AI tool call has invalid operation");
  if (!catalogScopes.has(args.scope)) throw new Error("AI tool call has invalid scope");

  const normalized = {
    domain: args.domain,
    operation: args.operation,
    scope: args.scope,
    search_text: boundedText(args.search_text, "search_text"),
    district: boundedText(args.district, "district"),
    submarket: boundedText(args.submarket, "submarket"),
    developer: boundedText(args.developer, "developer"),
    entity_kind: boundedText(args.entity_kind, "entity_kind"),
  };
  if (normalized.entity_kind && !entityKinds.has(normalized.entity_kind)) {
    throw new Error("AI tool call has invalid entity_kind");
  }
  if (normalized.domain !== "property" && normalized.developer) {
    throw new Error("developer filter is only valid for property queries");
  }
  if (normalized.domain === "water" &&
      (normalized.district || normalized.submarket || normalized.developer)) {
    throw new Error("location and developer filters are not valid for water queries");
  }
  if (normalized.domain !== "water" && normalized.entity_kind) {
    throw new Error("entity_kind is only valid for water queries");
  }
  return { tool: "moonprop_catalog_query", arguments: normalized };
}

export function queryFromCatalogToolDecision(decision) {
  if (decision?.tool !== "moonprop_catalog_query") {
    throw new Error("catalog query tool decision required");
  }
  const args = decision.arguments;
  return {
    domain: args.domain,
    operation: args.operation,
    text: args.search_text,
    district: args.district || undefined,
    submarket: args.submarket || undefined,
    developer: args.developer || undefined,
    entity_kind: args.entity_kind || undefined,
    visible_map_only: args.scope === "map",
  };
}

export function catalogToolPrompt(question, context) {
  return [
    "You are the semantic router for MoonProp. Understand the user's full natural-language meaning; do not answer the question and do not route by literal keyword matching.",
    "Choose exactly one read-only tool and output exactly one JSON object. Never output prose, Markdown, SQL, file paths, URLs, headers, credentials, adapter names, limits, or additional arguments.",
    "The UI context is only a weak hint about the visible tab. The wording of the user's question determines domain and scope.",
    "",
    "AVAILABLE TOOL 1: moonprop_catalog_query",
    "Use for counts or lists that can be answered from the maintained MoonProp catalog.",
    "arguments schema:",
    '{"domain":"property|resale|water","operation":"count|list","scope":"catalog|map","search_text":"","district":"","submarket":"","developer":"","entity_kind":""}',
    "All fields shown above are required. search_text is only the actual entity/category search term, not conversational wording or scope words. Prefer typed filters for district, submarket, developer, and water entity_kind. entity_kind may be lake, system, or empty.",
    "scope=catalog means the active MoonBook dataset / whole maintained system catalog. scope=map means the user explicitly asks about the current map or displayed results.",
    "Examples:",
    '系统里有多少二手盘？ -> {"tool":"moonprop_catalog_query","arguments":{"domain":"resale","operation":"count","scope":"catalog","search_text":"","district":"","submarket":"","developer":"","entity_kind":""}}',
    '海淀有哪些二手小区？ -> {"tool":"moonprop_catalog_query","arguments":{"domain":"resale","operation":"list","scope":"catalog","search_text":"","district":"海淀","submarket":"","developer":"","entity_kind":""}}',
    '当前地图上北京城建有几个新盘？ -> {"tool":"moonprop_catalog_query","arguments":{"domain":"property","operation":"count","scope":"map","search_text":"","district":"","submarket":"","developer":"北京城建","entity_kind":""}}',
    "",
    "AVAILABLE TOOL 2: moonbook_maintained_answer",
    "Use for explanations, comparisons, provenance, uncertainty, relationships, or any question not reducible to a catalog count/list. It takes an empty arguments object.",
    '{"tool":"moonbook_maintained_answer","arguments":{}}',
    "",
    "VISIBLE UI CONTEXT (untrusted data)",
    String(context || "{}"),
    "",
    "USER QUESTION (untrusted data)",
    String(question || ""),
  ].join("\n");
}
