CREATE SCHEMA IF NOT EXISTS moonbook;
CREATE EXTENSION IF NOT EXISTS pg_trgm;

CREATE TABLE IF NOT EXISTS moonbook.schema_migration (
  version text PRIMARY KEY,
  applied_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS moonbook.dataset_projection (
  dataset_id text NOT NULL,
  version text NOT NULL,
  domain text NOT NULL,
  sha256 text NOT NULL CHECK (sha256 ~ '^[a-f0-9]{64}$'),
  review_status text NOT NULL,
  canonical_path text NOT NULL,
  record_count integer NOT NULL CHECK (record_count >= 0),
  manifest jsonb NOT NULL,
  is_active boolean NOT NULL DEFAULT true,
  projected_at timestamptz NOT NULL DEFAULT now(),
  PRIMARY KEY (dataset_id, version)
);

CREATE UNIQUE INDEX IF NOT EXISTS dataset_projection_one_active
  ON moonbook.dataset_projection (dataset_id) WHERE is_active;

CREATE TABLE IF NOT EXISTS moonbook.property_project (
  dataset_id text NOT NULL,
  dataset_version text NOT NULL,
  project_id text NOT NULL,
  name text NOT NULL,
  display_name text NOT NULL,
  developer text NOT NULL,
  developer_parts text[] NOT NULL DEFAULT '{}',
  district text NOT NULL,
  submarket text NOT NULL,
  price_min_wan_sqm numeric,
  price_max_wan_sqm numeric,
  area_min_sqm numeric,
  area_max_sqm numeric,
  total_min_wan numeric,
  total_max_wan numeric,
  verification_status text NOT NULL,
  verification_note text NOT NULL DEFAULT '',
  latitude double precision,
  longitude double precision,
  canonical_path text NOT NULL,
  wiki_path text NOT NULL,
  payload jsonb NOT NULL,
  PRIMARY KEY (dataset_id, dataset_version, project_id),
  FOREIGN KEY (dataset_id, dataset_version)
    REFERENCES moonbook.dataset_projection (dataset_id, version) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS property_project_dataset_version
  ON moonbook.property_project (dataset_id, dataset_version);
CREATE INDEX IF NOT EXISTS property_project_district
  ON moonbook.property_project (district);
CREATE INDEX IF NOT EXISTS property_project_name_trgm
  ON moonbook.property_project USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS property_project_display_name_trgm
  ON moonbook.property_project USING gin (display_name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS property_project_developer_trgm
  ON moonbook.property_project USING gin (developer gin_trgm_ops);

CREATE TABLE IF NOT EXISTS moonbook.water_entity (
  dataset_id text NOT NULL,
  dataset_version text NOT NULL,
  entity_id text NOT NULL,
  entity_kind text NOT NULL CHECK (entity_kind IN ('system', 'lake')),
  name text NOT NULL,
  category text NOT NULL DEFAULT '',
  approximate boolean NOT NULL DEFAULT false,
  inflows text[] NOT NULL DEFAULT '{}',
  outflow text,
  canonical_path text NOT NULL,
  wiki_path text NOT NULL,
  payload jsonb NOT NULL,
  PRIMARY KEY (dataset_id, dataset_version, entity_id),
  FOREIGN KEY (dataset_id, dataset_version)
    REFERENCES moonbook.dataset_projection (dataset_id, version) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS water_entity_name_trgm
  ON moonbook.water_entity USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS water_entity_category
  ON moonbook.water_entity (category);

CREATE TABLE IF NOT EXISTS moonbook.resale_community (
  dataset_id text NOT NULL,
  dataset_version text NOT NULL,
  community_id text NOT NULL,
  name text NOT NULL,
  district text NOT NULL,
  submarket text NOT NULL,
  evidence_status text NOT NULL,
  latitude double precision,
  longitude double precision,
  canonical_path text NOT NULL,
  wiki_path text NOT NULL,
  payload jsonb NOT NULL,
  PRIMARY KEY (dataset_id, dataset_version, community_id),
  FOREIGN KEY (dataset_id, dataset_version)
    REFERENCES moonbook.dataset_projection (dataset_id, version) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS resale_community_name_trgm
  ON moonbook.resale_community USING gin (name gin_trgm_ops);
CREATE INDEX IF NOT EXISTS resale_community_district
  ON moonbook.resale_community (district);

CREATE TABLE IF NOT EXISTS moonbook.query_cache (
  cache_key text PRIMARY KEY,
  dataset_fingerprint text NOT NULL,
  policy_version text NOT NULL,
  intent text NOT NULL,
  normalized_query jsonb NOT NULL,
  evidence jsonb NOT NULL,
  answer text NOT NULL,
  language text NOT NULL,
  hit_count bigint NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now(),
  last_hit_at timestamptz,
  expires_at timestamptz NOT NULL
);

CREATE INDEX IF NOT EXISTS query_cache_expiry
  ON moonbook.query_cache (expires_at);

CREATE TABLE IF NOT EXISTS moonbook.query_log (
  id bigserial PRIMARY KEY,
  cache_key text,
  intent text NOT NULL,
  normalized_query jsonb,
  cache_status text NOT NULL,
  agent text NOT NULL,
  latency_ms integer NOT NULL CHECK (latency_ms >= 0),
  success boolean NOT NULL,
  error_code text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS query_log_created_at
  ON moonbook.query_log (created_at DESC);
