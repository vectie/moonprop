import pg from "pg";

const { Pool } = pg;
const defaultDatabaseUrl = "postgresql://127.0.0.1:15432/moonprop";
let sharedPool;

export function databaseUrl() {
  return String(process.env.MOONPROP_DATABASE_URL || defaultDatabaseUrl).trim();
}

export function databasePool() {
  if (!sharedPool) {
    const configuredSize = Number(process.env.MOONPROP_DATABASE_POOL_SIZE || 6);
    sharedPool = new Pool({
      connectionString: databaseUrl(),
      max: Number.isInteger(configuredSize) && configuredSize >= 1 && configuredSize <= 32
        ? configuredSize
        : 6,
      idleTimeoutMillis: 30_000,
      connectionTimeoutMillis: 2_000,
      application_name: "moonprop-moonbook-keeper",
    });
  }
  return sharedPool;
}

export async function databaseReady(pool = databasePool()) {
  try {
    const result = await pool.query(
      "SELECT EXISTS (SELECT 1 FROM information_schema.schemata WHERE schema_name = 'moonbook') AS migrated",
    );
    return result.rows[0]?.migrated === true;
  } catch {
    return false;
  }
}

export async function closeDatabase() {
  if (!sharedPool) return;
  const pool = sharedPool;
  sharedPool = undefined;
  await pool.end();
}
