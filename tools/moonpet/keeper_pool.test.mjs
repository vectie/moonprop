import test from "node:test";
import assert from "node:assert/strict";
import { KeeperPool } from "./keeper_pool.mjs";

test("keeper pool bounds concurrent work and drains its queue", async () => {
  const pool = new KeeperPool(2);
  let active = 0;
  let peak = 0;
  const releases = [];
  const jobs = Array.from({ length: 4 }, (_, index) => pool.run(async () => {
    active += 1;
    peak = Math.max(peak, active);
    await new Promise((resolve) => releases.push(resolve));
    active -= 1;
    return index;
  }));
  await new Promise((resolve) => setImmediate(resolve));
  assert.deepEqual(pool.stats(), { size: 2, active: 2, queued: 2, completed: 0 });
  releases.splice(0).forEach((release) => release());
  await new Promise((resolve) => setImmediate(resolve));
  releases.splice(0).forEach((release) => release());
  assert.deepEqual(await Promise.all(jobs), [0, 1, 2, 3]);
  assert.equal(peak, 2);
  assert.deepEqual(pool.stats(), { size: 2, active: 0, queued: 0, completed: 4 });
});
