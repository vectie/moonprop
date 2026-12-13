///|
let sql_upsert_dataset : String =
  #|INSERT INTO moonbook.dataset_projection (
  #|      dataset_id, version, domain, sha256, review_status,
  #|      canonical_path, record_count, manifest, is_active, projected_at
  #|    ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8::jsonb, true, now())
  #|    ON CONFLICT (dataset_id, version) DO UPDATE SET
  #|      domain = EXCLUDED.domain,
  #|      sha256 = EXCLUDED.sha256,
  #|      review_status = EXCLUDED.review_status,
  #|      canonical_path = EXCLUDED.canonical_path,
  #|      record_count = EXCLUDED.record_count,
  #|      manifest = EXCLUDED.manifest,
  #|      is_active = true,
  #|      projected_at = now()

///|
let sql_insert_project : String =
  #|INSERT INTO moonbook.property_project (
  #|          dataset_id, dataset_version, project_id, name, display_name,
  #|          developer, developer_parts, district, submarket,
  #|          price_min_wan_sqm, price_max_wan_sqm, area_min_sqm, area_max_sqm,
  #|          total_min_wan, total_max_wan, verification_status, verification_note,
  #|          latitude, longitude, canonical_path, wiki_path, payload
  #|        ) VALUES (
  #|          $1, $2, $3, $4, $5, $6, $7, $8, $9,
  #|          $10, $11, $12, $13, $14, $15, $16, $17,
  #|          $18, $19, $20, $21, $22::jsonb
  #|        )

///|
let sql_insert_water : String =
  #|INSERT INTO moonbook.water_entity (
  #|            dataset_id, dataset_version, entity_id, entity_kind, name,
  #|            category, approximate, inflows, outflow, canonical_path, wiki_path, payload
  #|          ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12::jsonb)

///|
let sql_insert_resale : String =
  #|INSERT INTO moonbook.resale_community (
  #|          dataset_id, dataset_version, community_id, name, district,
  #|          submarket, evidence_status, latitude, longitude,
  #|          canonical_path, wiki_path, payload
  #|        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12::jsonb)

///|
let sql_fingerprint : String =
  #|SELECT string_agg(dataset_id || ':' || version || ':' || sha256, '|' ORDER BY dataset_id) AS fingerprint
  #|    FROM moonbook.dataset_projection
  #|    WHERE is_active

///|
let sql_active : String =
  #|SELECT dataset_id, version, sha256, review_status, canonical_path
  #|    FROM moonbook.dataset_projection
  #|    WHERE dataset_id = $1 AND is_active

///|
let sql_properties : String =
  #|SELECT p.project_id, p.name, p.display_name, p.developer,
  #|      p.developer_parts, p.district, p.submarket, p.verification_status,
  #|      p.verification_note, p.canonical_path, p.wiki_path,
  #|      d.dataset_id, d.version AS dataset_version, d.sha256 AS dataset_sha256,
  #|      d.review_status,
  #|      ((p.name ILIKE '%' || $1 || '%' OR p.display_name ILIKE '%' || $1 || '%')
  #|        AND cardinality(p.developer_parts) <= 1) AS direct_name_match,
  #|      (p.developer ILIKE '%' || $1 || '%') AS developer_match,
  #|      (p.district ILIKE '%' || $1 || '%' OR p.submarket ILIKE '%' || $1 || '%') AS location_match
  #|    FROM moonbook.property_project p
  #|    JOIN moonbook.dataset_projection d
  #|      ON d.dataset_id = p.dataset_id
  #|      AND d.version = p.dataset_version
  #|      AND d.is_active
  #|    WHERE ($1 = '' OR p.name ILIKE '%' || $1 || '%'
  #|       OR p.display_name ILIKE '%' || $1 || '%'
  #|       OR p.developer ILIKE '%' || $1 || '%'
  #|       OR p.district ILIKE '%' || $1 || '%'
  #|       OR p.submarket ILIKE '%' || $1 || '%')
  #|      AND ($2 = '' OR p.district ILIKE '%' || $2 || '%')
  #|      AND ($3 = '' OR p.submarket ILIKE '%' || $3 || '%')
  #|      AND ($4 = '' OR p.developer ILIKE '%' || $4 || '%')
  #|    ORDER BY p.district, p.display_name

///|
let sql_water : String =
  #|SELECT w.entity_id, w.entity_kind, w.name, w.category, w.approximate,
  #|      w.inflows, w.outflow, w.canonical_path, w.wiki_path
  #|    FROM moonbook.water_entity w
  #|    JOIN moonbook.dataset_projection d
  #|      ON d.dataset_id = w.dataset_id AND d.version = w.dataset_version AND d.is_active
  #|    WHERE ($1 = '' OR w.name ILIKE '%' || $1 || '%' OR w.category ILIKE '%' || $1 || '%')
  #|      AND ($2::text IS NULL OR w.entity_kind = $2)
  #|    ORDER BY w.entity_kind, w.name

///|
let sql_resale : String =
  #|SELECT r.community_id, r.name, r.district, r.submarket,
  #|      r.evidence_status, r.canonical_path, r.wiki_path
  #|    FROM moonbook.resale_community r
  #|    JOIN moonbook.dataset_projection d
  #|      ON d.dataset_id = r.dataset_id AND d.version = r.dataset_version AND d.is_active
  #|    WHERE ($1 = '' OR r.name ILIKE '%' || $1 || '%'
  #|      OR r.district ILIKE '%' || $1 || '%'
  #|      OR r.submarket ILIKE '%' || $1 || '%')
  #|      AND ($2 = '' OR r.district ILIKE '%' || $2 || '%')
  #|      AND ($3 = '' OR r.submarket ILIKE '%' || $3 || '%')
  #|    ORDER BY r.district, r.name

///|
let sql_hit : String =
  #|UPDATE moonbook.query_cache
  #|    SET hit_count = hit_count + 1, last_hit_at = now()
  #|    WHERE cache_key = $1 AND expires_at > now()
  #|    RETURNING answer, evidence, intent, normalized_query, language, hit_count

///|
let sql_cache : String =
  #|INSERT INTO moonbook.query_cache (
  #|      cache_key, dataset_fingerprint, policy_version, intent,
  #|      normalized_query, evidence, answer, language, expires_at
  #|    ) VALUES ($1, $2, $3, $4, $5::jsonb, $6::jsonb, $7, $8, now() + ($9 * interval '1 second'))
  #|    ON CONFLICT (cache_key) DO UPDATE SET
  #|      dataset_fingerprint = EXCLUDED.dataset_fingerprint,
  #|      policy_version = EXCLUDED.policy_version,
  #|      normalized_query = EXCLUDED.normalized_query,
  #|      evidence = EXCLUDED.evidence,
  #|      answer = EXCLUDED.answer,
  #|      language = EXCLUDED.language,
  #|      hit_count = 0,
  #|      created_at = now(),
  #|      last_hit_at = NULL,
  #|      expires_at = EXCLUDED.expires_at

///|
let sql_log : String =
  #|INSERT INTO moonbook.query_log (
  #|      cache_key, intent, normalized_query, cache_status,
  #|      agent, latency_ms, success, error_code
  #|    ) VALUES ($1, $2, $3::jsonb, $4, $5, $6, $7, $8)
