import { createHash } from "node:crypto";

export const keeperPolicyVersion = "moonbook-keeper-query.v1";

export function stableJson(value) {
  if (Array.isArray(value)) return `[${value.map(stableJson).join(",")}]`;
  if (value && typeof value === "object") {
    return `{${Object.keys(value).sort().map((key) =>
      `${JSON.stringify(key)}:${stableJson(value[key])}`).join(",")}}`;
  }
  return JSON.stringify(value);
}

function cleanPropertyTerm(value) {
  return value
    .replace(/^[请帮我查一下问看看]+/u, "")
    .replace(/(?:在)?(?:当前)?地图(?:上|里|中)?/gu, "")
    .replace(/(?:一共|总共)?(?:有)?(?:几个|多少个?|几处|哪些|哪几个|列出)(?:新房|楼盘|盘|项目|小区)?/gu, "")
    .replace(/(?:的新房|的楼盘|的盘|的项目)$/u, "")
    .replace(/[？?！!。,.，\s]+/gu, "")
    .trim();
}

function cleanDomainTerm(value, domainWords) {
  return value
    .replace(/^[请帮我查一下问看看]+/u, "")
    .replace(/(?:在)?(?:当前)?地图(?:上|里|中)?/gu, "")
    .replace(/(?:一共|总共)?(?:有)?(?:几个|多少个?|几处|哪些|哪几个|列出)/gu, "")
    .replace(domainWords, "")
    .replace(/[？?！!。,.，\s]+/gu, "")
    .trim();
}

export function classifyKeeperQuestion(question, context = "") {
  const text = String(question || "").trim();
  const contextText = String(context || "");
  const propertyMode = /(?:^|;)\s*mode=property(?:;|$)/.test(contextText);
  const waterMode = /(?:^|;)\s*mode=water(?:;|$)/.test(contextText);
  const resaleMode = /(?:^|;)\s*mode=resale(?:;|$)/.test(contextText);
  const count = /几个|多少|几处|how many|count/iu.test(text);
  const list = /哪些|哪几个|列出|有哪些|show|list/iu.test(text);
  if (!count && !list) return null;
  const operation = count ? "count" : "list";

  if (resaleMode || /二手|小区/u.test(text)) {
    const term = cleanDomainTerm(text, /(?:二手房?|二手小区|小区|社区)/gu);
    if (term.length > 80) return null;
    return {
      domain: "resale",
      operation,
      text: term,
      fields: ["name", "district", "submarket"],
      visible_map_only: true,
    };
  }

  if (waterMode || /河流|河道|湖泊|水系|水体/u.test(text)) {
    if (/上游|下游|来源|流向|补水/u.test(text)) return null;
    const entityKind = /湖泊|湖/u.test(text) ? "lake" :
      /河流|河道/u.test(text) ? "system" : null;
    const term = cleanDomainTerm(text, /(?:河流|河道|湖泊|湖|水系|水体)/gu);
    if (term.length > 80) return null;
    return {
      domain: "water",
      operation,
      text: term,
      entity_kind: entityKind,
      fields: ["name", "category"],
      visible_map_only: true,
    };
  }

  const propertyLanguage = /楼盘|新房|开发商|项目|几个盘|多少盘/u.test(text);
  if (!propertyMode && !propertyLanguage) return null;
  const term = cleanPropertyTerm(text);
  if (!term || term.length > 80) return null;
  return {
    domain: "property",
    operation,
    text: term,
    fields: ["name", "display_name", "developer", "district", "submarket"],
    include_joint_developments: true,
    visible_map_only: true,
  };
}

export function queryLanguage(question) {
  return /[\u3400-\u9fff]/u.test(String(question || "")) ? "zh-CN" : "en";
}

export function cacheKeyFor({ fingerprint, query, language, policyVersion = keeperPolicyVersion }) {
  return createHash("sha256").update(stableJson({
    fingerprint,
    language,
    policy_version: policyVersion,
    query,
  })).digest("hex");
}

export function developerParts(value) {
  return String(value || "")
    .split(/[×xX、,，&＆/+]/u)
    .map((part) => part.trim())
    .filter(Boolean);
}

export async function datasetFingerprint(client) {
  const result = await client.query(`
    SELECT string_agg(dataset_id || ':' || version || ':' || sha256, '|' ORDER BY dataset_id) AS fingerprint
    FROM moonbook.dataset_projection
    WHERE is_active
  `);
  return result.rows[0]?.fingerprint || "empty";
}

async function activeDataset(client, datasetId) {
  const result = await client.query(`
    SELECT dataset_id, version, sha256, review_status, canonical_path
    FROM moonbook.dataset_projection
    WHERE dataset_id = $1 AND is_active
  `, [datasetId]);
  const row = result.rows[0];
  return row ? {
    id: row.dataset_id,
    version: row.version,
    sha256: row.sha256,
    review_status: row.review_status,
    canonical_path: row.canonical_path,
  } : null;
}

export async function queryProperties(client, query) {
  if (query?.domain !== "property" || !["count", "list"].includes(query?.operation)) {
    throw new Error("unsupported structured keeper query");
  }
  const term = String(query.text || "").trim();
  if (!term) throw new Error("structured property query requires text");
  const result = await client.query(`
    SELECT p.project_id, p.name, p.display_name, p.developer,
      p.developer_parts, p.district, p.submarket, p.verification_status,
      p.verification_note, p.canonical_path, p.wiki_path,
      d.dataset_id, d.version AS dataset_version, d.sha256 AS dataset_sha256,
      d.review_status,
      ((p.name ILIKE '%' || $1 || '%' OR p.display_name ILIKE '%' || $1 || '%')
        AND cardinality(p.developer_parts) <= 1) AS direct_name_match,
      (p.developer ILIKE '%' || $1 || '%') AS developer_match,
      (p.district ILIKE '%' || $1 || '%' OR p.submarket ILIKE '%' || $1 || '%') AS location_match
    FROM moonbook.property_project p
    JOIN moonbook.dataset_projection d
      ON d.dataset_id = p.dataset_id
      AND d.version = p.dataset_version
      AND d.is_active
    WHERE p.name ILIKE '%' || $1 || '%'
       OR p.display_name ILIKE '%' || $1 || '%'
       OR p.developer ILIKE '%' || $1 || '%'
       OR p.district ILIKE '%' || $1 || '%'
       OR p.submarket ILIKE '%' || $1 || '%'
    ORDER BY p.district, p.display_name
  `, [term]);
  const matches = result.rows.map((row) => ({
    id: row.project_id,
    name: row.display_name,
    developer: row.developer,
    developer_parts: row.developer_parts,
    district: row.district,
    submarket: row.submarket,
    verification_status: row.verification_status,
    verification_note: row.verification_note,
    match: row.direct_name_match ? "name" : row.developer_match ? "developer" : "location",
    joint_development: row.developer_parts.length > 1,
    citations: [row.canonical_path, row.wiki_path],
  }));
  const dataset = await activeDataset(client, "moonprop.real-estate.beijing-new-homes");
  return {
    protocol: "moonbook.keeper-evidence.v1",
    query,
    dataset,
    result: {
      count: matches.length,
      directly_named_count: matches.filter((row) => row.match === "name").length,
      joint_development_count: matches.filter((row) => row.joint_development).length,
      matches,
    },
    evidence_boundary: "Database rows are a rebuildable projection of review-gated canonical MoonBook data, not live availability or recommendations.",
    citations: [...new Set([
      dataset?.canonical_path,
      "wiki/entities/property/index.md",
      ...matches.flatMap((row) => row.citations),
    ].filter(Boolean))],
  };
}

export async function queryWater(client, query) {
  if (query?.domain !== "water" || !["count", "list"].includes(query?.operation)) {
    throw new Error("unsupported structured water query");
  }
  const term = String(query.text || "").trim();
  const kind = query.entity_kind || null;
  const result = await client.query(`
    SELECT w.entity_id, w.entity_kind, w.name, w.category, w.approximate,
      w.inflows, w.outflow, w.canonical_path, w.wiki_path
    FROM moonbook.water_entity w
    JOIN moonbook.dataset_projection d
      ON d.dataset_id = w.dataset_id AND d.version = w.dataset_version AND d.is_active
    WHERE ($1 = '' OR w.name ILIKE '%' || $1 || '%' OR w.category ILIKE '%' || $1 || '%')
      AND ($2::text IS NULL OR w.entity_kind = $2)
    ORDER BY w.entity_kind, w.name
  `, [term, kind]);
  const dataset = await activeDataset(client, "moonprop.water.beijing-sixth-ring");
  const matches = result.rows.map((row) => ({
    id: row.entity_id,
    name: row.name,
    entity_kind: row.entity_kind,
    category: row.category,
    approximate: row.approximate,
    inflows: row.inflows,
    outflow: row.outflow,
    citations: [row.canonical_path, row.wiki_path],
  }));
  return {
    protocol: "moonbook.keeper-evidence.v1",
    query,
    dataset,
    result: { count: matches.length, matches },
    evidence_boundary: "Water rows include approximate and source-level-review-gated records; they are not engineering survey data.",
    citations: [...new Set([
      dataset?.canonical_path,
      "wiki/entities/water/index.md",
      ...matches.flatMap((row) => row.citations),
    ].filter(Boolean))],
  };
}

export async function queryResale(client, query) {
  if (query?.domain !== "resale" || !["count", "list"].includes(query?.operation)) {
    throw new Error("unsupported structured resale query");
  }
  const term = String(query.text || "").trim();
  const result = await client.query(`
    SELECT r.community_id, r.name, r.district, r.submarket,
      r.evidence_status, r.canonical_path, r.wiki_path
    FROM moonbook.resale_community r
    JOIN moonbook.dataset_projection d
      ON d.dataset_id = r.dataset_id AND d.version = r.dataset_version AND d.is_active
    WHERE $1 = '' OR r.name ILIKE '%' || $1 || '%'
      OR r.district ILIKE '%' || $1 || '%'
      OR r.submarket ILIKE '%' || $1 || '%'
    ORDER BY r.district, r.name
  `, [term]);
  const dataset = await activeDataset(client, "moonprop.real-estate.beijing-resale-communities");
  const matches = result.rows.map((row) => ({
    id: row.community_id,
    name: row.name,
    district: row.district,
    submarket: row.submarket,
    evidence_status: row.evidence_status,
    citations: [row.canonical_path],
  }));
  return {
    protocol: "moonbook.keeper-evidence.v1",
    query,
    dataset,
    result: { count: matches.length, matches },
    evidence_boundary: "Resale community rows are non-exhaustive, review-gated map candidates and do not establish building-level eligibility or listings.",
    citations: [...new Set([
      dataset?.canonical_path,
      "wiki/sources/beijing-resale-community-candidates.md",
      ...matches.flatMap((row) => row.citations),
    ].filter(Boolean))],
  };
}

export async function queryKeeperEvidence(client, query) {
  if (query?.domain === "property") return queryProperties(client, query);
  if (query?.domain === "water") return queryWater(client, query);
  if (query?.domain === "resale") return queryResale(client, query);
  throw new Error("unsupported structured keeper query domain");
}

export async function getCachedAnswer(client, cacheKey) {
  const result = await client.query(`
    UPDATE moonbook.query_cache
    SET hit_count = hit_count + 1, last_hit_at = now()
    WHERE cache_key = $1 AND expires_at > now()
    RETURNING answer, evidence, intent, normalized_query, language, hit_count
  `, [cacheKey]);
  return result.rows[0] || null;
}

export async function putCachedAnswer(client, {
  cacheKey, fingerprint, query, evidence, answer, language,
  policyVersion = keeperPolicyVersion, ttlSeconds = 86_400,
}) {
  await client.query(`
    INSERT INTO moonbook.query_cache (
      cache_key, dataset_fingerprint, policy_version, intent,
      normalized_query, evidence, answer, language, expires_at
    ) VALUES ($1, $2, $3, $4, $5::jsonb, $6::jsonb, $7, $8, now() + ($9 * interval '1 second'))
    ON CONFLICT (cache_key) DO UPDATE SET
      dataset_fingerprint = EXCLUDED.dataset_fingerprint,
      policy_version = EXCLUDED.policy_version,
      normalized_query = EXCLUDED.normalized_query,
      evidence = EXCLUDED.evidence,
      answer = EXCLUDED.answer,
      language = EXCLUDED.language,
      hit_count = 0,
      created_at = now(),
      last_hit_at = NULL,
      expires_at = EXCLUDED.expires_at
  `, [cacheKey, fingerprint, policyVersion, `${query.domain}.${query.operation}`,
    JSON.stringify(query), JSON.stringify(evidence), answer, language, ttlSeconds]);
}

export async function recordQuery(client, {
  cacheKey = null, query = null, cacheStatus, agent, latencyMs,
  success, errorCode = null,
}) {
  await client.query(`
    INSERT INTO moonbook.query_log (
      cache_key, intent, normalized_query, cache_status,
      agent, latency_ms, success, error_code
    ) VALUES ($1, $2, $3::jsonb, $4, $5, $6, $7, $8)
  `, [cacheKey, query ? `${query.domain}.${query.operation}` : "wiki.freeform",
    query ? JSON.stringify(query) : null, cacheStatus, agent,
    Math.max(0, Math.round(latencyMs)), success, errorCode]);
}
