#!/usr/bin/env node

import { createHash } from "node:crypto";
import { readFile, readdir } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { closeDatabase, databasePool, databaseReady, databaseUrl } from "./client.mjs";
import { developerParts, queryProperties, queryResale, queryWater } from "./query.mjs";

const toolRoot = dirname(fileURLToPath(import.meta.url));
const bookRoot = resolve(toolRoot, "../..");

async function json(path) {
  return JSON.parse(await readFile(path, "utf8"));
}

async function migrate(pool = databasePool()) {
  const schemaRoot = resolve(toolRoot, "schema");
  const files = (await readdir(schemaRoot)).filter((name) => name.endsWith(".sql")).sort();
  for (const file of files) {
    const version = file.replace(/\.sql$/, "");
    const exists = await pool.query(
      "SELECT to_regclass('moonbook.schema_migration') AS table_name",
    );
    if (exists.rows[0]?.table_name) {
      const applied = await pool.query(
        "SELECT 1 FROM moonbook.schema_migration WHERE version = $1",
        [version],
      );
      if (applied.rowCount) continue;
    }
    const client = await pool.connect();
    try {
      await client.query("BEGIN");
      await client.query(await readFile(resolve(schemaRoot, file), "utf8"));
      await client.query(
        "INSERT INTO moonbook.schema_migration (version) VALUES ($1) ON CONFLICT DO NOTHING",
        [version],
      );
      await client.query("COMMIT");
    } catch (error) {
      await client.query("ROLLBACK");
      throw error;
    } finally {
      client.release();
    }
  }
  return files;
}

function recordCount(data) {
  if (Array.isArray(data.projects)) return data.projects.length;
  if (Array.isArray(data.communities)) return data.communities.length;
  return (data.systems?.length || 0) + (data.lakes?.length || 0);
}

async function syncDataset(client, registryEntry) {
  const manifest = await json(resolve(bookRoot, registryEntry.manifest));
  const canonicalText = await readFile(resolve(bookRoot, manifest.canonical_path), "utf8");
  const canonicalSha256 = createHash("sha256").update(canonicalText).digest("hex");
  if (canonicalSha256 !== manifest.sha256) {
    return {
      dataset_id: manifest.dataset_id,
      version: manifest.version,
      skipped: true,
      reason: "canonical_sha256_mismatch",
      expected_sha256: manifest.sha256,
      actual_sha256: canonicalSha256,
    };
  }
  const data = JSON.parse(canonicalText);
  await client.query(
    "UPDATE moonbook.dataset_projection SET is_active = false WHERE dataset_id = $1",
    [manifest.dataset_id],
  );
  await client.query(`
    INSERT INTO moonbook.dataset_projection (
      dataset_id, version, domain, sha256, review_status,
      canonical_path, record_count, manifest, is_active, projected_at
    ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8::jsonb, true, now())
    ON CONFLICT (dataset_id, version) DO UPDATE SET
      domain = EXCLUDED.domain,
      sha256 = EXCLUDED.sha256,
      review_status = EXCLUDED.review_status,
      canonical_path = EXCLUDED.canonical_path,
      record_count = EXCLUDED.record_count,
      manifest = EXCLUDED.manifest,
      is_active = true,
      projected_at = now()
  `, [manifest.dataset_id, manifest.version, manifest.domain, manifest.sha256,
    manifest.review_status, manifest.canonical_path, recordCount(data),
    JSON.stringify(manifest)]);

  if (Array.isArray(data.projects)) {
    await client.query(
      "DELETE FROM moonbook.property_project WHERE dataset_id = $1 AND dataset_version = $2",
      [manifest.dataset_id, manifest.version],
    );
    for (const project of data.projects) {
      await client.query(`
        INSERT INTO moonbook.property_project (
          dataset_id, dataset_version, project_id, name, display_name,
          developer, developer_parts, district, submarket,
          price_min_wan_sqm, price_max_wan_sqm, area_min_sqm, area_max_sqm,
          total_min_wan, total_max_wan, verification_status, verification_note,
          latitude, longitude, canonical_path, wiki_path, payload
        ) VALUES (
          $1, $2, $3, $4, $5, $6, $7, $8, $9,
          $10, $11, $12, $13, $14, $15, $16, $17,
          $18, $19, $20, $21, $22::jsonb
        )
      `, [manifest.dataset_id, manifest.version, project.id, project.name,
        project.display_name, project.developer, developerParts(project.developer),
        project.district, project.submarket, project.price_min_wan_sqm,
        project.price_max_wan_sqm, project.area_min_sqm, project.area_max_sqm,
        project.total_min_wan, project.total_max_wan, project.verification_status,
        project.verification_note || "", project.location?.[0] ?? null,
        project.location?.[1] ?? null, manifest.canonical_path,
        `wiki/entities/property/${project.id}.md`, JSON.stringify(project)]);
    }
  }

  if (Array.isArray(data.systems) || Array.isArray(data.lakes)) {
    await client.query(
      "DELETE FROM moonbook.water_entity WHERE dataset_id = $1 AND dataset_version = $2",
      [manifest.dataset_id, manifest.version],
    );
    for (const [kind, rows] of [["system", data.systems || []], ["lake", data.lakes || []]]) {
      for (const entity of rows) {
        await client.query(`
          INSERT INTO moonbook.water_entity (
            dataset_id, dataset_version, entity_id, entity_kind, name,
            category, approximate, inflows, outflow, canonical_path, wiki_path, payload
          ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12::jsonb)
        `, [manifest.dataset_id, manifest.version, entity.id, kind, entity.name,
          entity.cat || "", Boolean(entity.approx), entity.inflows || [],
          entity.outflow || null, manifest.canonical_path,
          `wiki/entities/water/${entity.id}.md`, JSON.stringify(entity)]);
      }
    }
  }

  if (Array.isArray(data.communities)) {
    await client.query(
      "DELETE FROM moonbook.resale_community WHERE dataset_id = $1 AND dataset_version = $2",
      [manifest.dataset_id, manifest.version],
    );
    for (const community of data.communities) {
      await client.query(`
        INSERT INTO moonbook.resale_community (
          dataset_id, dataset_version, community_id, name, district,
          submarket, evidence_status, latitude, longitude,
          canonical_path, wiki_path, payload
        ) VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9, $10, $11, $12::jsonb)
      `, [manifest.dataset_id, manifest.version, community.id, community.name,
        community.district, community.submarket, community.evidence_status,
        community.location?.[0] ?? null, community.location?.[1] ?? null,
        manifest.canonical_path, `wiki/entities/resale/${community.id}.md`,
        JSON.stringify(community)]);
    }
  }
  return { dataset_id: manifest.dataset_id, version: manifest.version, records: recordCount(data) };
}

async function sync(pool = databasePool()) {
  const registry = await json(resolve(bookRoot, "state/datasets.json"));
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    await client.query("SELECT pg_advisory_xact_lock(hashtext('moonprop-moonbook-sync'))");
    const datasets = [];
    for (const entry of registry.datasets.filter((row) => row.canonical)) {
      datasets.push(await syncDataset(client, entry));
    }
    await client.query("DELETE FROM moonbook.query_cache WHERE expires_at <= now()");
    await client.query("COMMIT");
    return datasets;
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}

async function main() {
  const command = process.argv[2] || "status";
  const pool = databasePool();
  try {
    if (command === "migrate") {
      console.log(JSON.stringify({ migrated: await migrate(pool), database: databaseUrl() }, null, 2));
    } else if (command === "sync") {
      await migrate(pool);
      console.log(JSON.stringify({ synced: await sync(pool) }, null, 2));
    } else if (command === "query-properties") {
      const query = { domain: "property", operation: "count", text: process.argv.slice(3).join(" ") };
      console.log(JSON.stringify(await queryProperties(pool, query), null, 2));
    } else if (command === "query-water") {
      const query = { domain: "water", operation: "count", text: process.argv.slice(3).join(" "), entity_kind: null };
      console.log(JSON.stringify(await queryWater(pool, query), null, 2));
    } else if (command === "query-resale") {
      const query = { domain: "resale", operation: "count", text: process.argv.slice(3).join(" ") };
      console.log(JSON.stringify(await queryResale(pool, query), null, 2));
    } else if (command === "status") {
      console.log(JSON.stringify({ ok: await databaseReady(pool), database: databaseUrl() }, null, 2));
    } else {
      throw new Error("usage: index.mjs {migrate|sync|query-properties <text>|query-water <text>|query-resale <text>|status}");
    }
  } finally {
    await closeDatabase();
  }
}

if (fileURLToPath(import.meta.url) === resolve(process.argv[1] || "")) {
  main().catch((error) => {
    console.error(error instanceof Error ? error.message : String(error));
    process.exitCode = 1;
  });
}

export { migrate, sync };
