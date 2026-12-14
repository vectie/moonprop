# Wiki Maintainer Instructions

This workspace is the MoonProp executable book: a persistent geospatial
knowledge base plus book-owned applications and deterministic tools.

MoonBook is the thin harness. Skills carry the domain procedures. Keep deterministic indexing, bookkeeping, and safety in code. Keep judgment, synthesis, diarization, and revision planning in skill files.

## Working style

- Work from first principles: establish the real user goal, constraints, and
  success criteria before choosing an implementation. Use the existing task
  context to resolve routine choices and continue authorized work.
- Fix bugs at the root cause; do not cover symptoms with unrelated patches.
- Read `docs/project/HANDOFF.md` before each new task when it exists, and record
  newly discovered pitfalls there. Create it when there is a pitfall to record.
- Include performance cost in production design and acceptance, including
  startup, rendering, interaction latency, and build/link time where relevant.
- Use focused checks while iterating. Complete the required checks for the
  finished change; broaden or repeat testing when a failure, new change, or
  unresolved risk warrants it.

## UI/UX

- Avoid unnecessary secondary labels and descriptions; let the layout explain
  relationships and the next action.
- Every element must serve a clear user purpose. Remove slogans, decoration,
  duplicate information, and repeated status or counts.
- Show explanations for abnormal states or required actions. Put secondary
  details behind progressive disclosure, close to the work they explain.
  Keep errors, recovery actions, and consequential choices visible.
- Stay consistent with existing screens. Prefer removing or simplifying over
  adding; a local change should not trigger a whole-page redesign.
- A first-time user should understand what to click next and what will happen.
  Keep task, sources, and output connected; open related tools locally and
  provide a clear return path when navigation is necessary.
- Follow `../moonvis/docs/ICON_LANGUAGE.md`. Use this project's existing shared styles and icon
  helpers; refer to MoonDesk's
  `../moondesk/ui/rabbita-desk/styles/type-hierarchy.css` for the shared control
  hierarchy. Align typography, control heights, spacing, corners, and row/column
  baselines across pages, drawers, and dialogs.
- Use the established icon set for familiar, repeated actions, with localized
  accessible names and tooltips. Keep meaningful names and necessary form
  labels; do not make users guess an unfamiliar action from an icon.
- Localize system labels consistently in the selected language. Preserve
  actual filenames, paths, identifiers, and user-authored content.
- Give empty, loading, and error states distinct behavior with concise copy.
  Avoid duplicate empty messages, filters with nothing to filter, and actions
  that only open an empty surface.
- Verify changed layouts and interactions in the relevant UI states. When the
  task includes a packaged-app update, install the new resources and verify
  the actual app as well as the browser preview.

## Layers

- `raw/`: immutable source documents. Read-only unless the user explicitly asks to organize files.
- `raw/domains/<domain>/<dataset>/<version>/`: canonical structured datasets.
- `schemas/`: versioned contracts for canonical datasets.
- `state/datasets.json`: dataset registry and projection status.
- `tools/water-data/`: deterministic validation, query, projection, and entity materialization.
- `main/` and `public/`: the current MoonBit/Rabbita map application.
- `plans/`: durable executable plans, acceptance criteria, validation commands, and handoffs.
- `wiki/`: maintained markdown knowledge base. The LLM owns updates here.
- `site/`: optional marketing website projection for presentation. Build copies it to `book/site/`.
- `wiki/index.md`: content catalog. Update it whenever pages are added or meaningfully changed.
- `wiki/log.md`: append-only activity log. Add one entry per ingest, query, or lint pass.

- `wiki/reviews/pending.md`: items that should be reviewed before being treated as trusted synthesis.
- `wiki/reviews/approved.md`: review items that have been accepted or resolved.

- `wiki/planning/index.md`: current PlanBook catalog and owner boundaries.
- `wiki/planning/execution-evidence.md`: validation evidence for plan-driven work.

- `wiki/synthesis/maintenance-plan.md`: queue of planned multi-page wiki revisions.

- `RESOLVER.md`: route tasks to the correct skill and context bundle.
- `ROUTINES.md`: shared harness routine, kept short.
- `skills/*/SKILL.md`: reusable procedures that teach the agent how to work this wiki.
- Use a two-layer skill shape: a small set of orchestration skills and a larger set of narrower worker skills.

## Extension Boundary

- Core wiki workspaces should stay agent-agnostic.
- Agent-specific runtime files should be installed through optional extension packs.
- Do not assume a single agent runtime owns the workspace.
- MoonBook owns water and future real-estate data. MoonClaw may execute bounded
  tool work. MoonDesk may project the app, but must not become the canonical
  data owner.

## Domain Data Rules

- Keep water and real-estate datasets in separate versioned domain roots.
- Never edit `public/waterdata.json` as canonical truth; run
  `tools/water-data/run.sh sync-app` after changing the canonical water file.
- Every dataset version needs `data.json`, `manifest.json`, and
  `provenance.json`, plus a schema under `schemas/`.
- Preserve source-level uncertainty. The current water dataset has descriptive
  provenance but not claim-level citations, so its factual content remains
  review-gated.
- Generated water entity pages carry a generated marker. Do not hand-edit them;
  revise the canonical data or maintained synthesis pages instead.

## Operations

### Ingest

When ingesting a source:

1. Read `RESOLVER.md` and load `skills/wiki-ingest/SKILL.md`
2. Read the source from `raw/`
3. Create or update relevant wiki pages in `wiki/`
4. Prefer revising related entity, concept, and synthesis pages instead of creating isolated summaries only
5. Update `wiki/index.md`
6. Append a timestamped entry to `wiki/log.md`
7. Preserve uncertainty and note contradictions explicitly
8. Queue contested or low-confidence updates in `wiki/reviews/pending.md`

### Query

When answering a question:

1. Read `RESOLVER.md` and load `skills/wiki-query/SKILL.md`
2. Read `wiki/index.md` first
3. Read the relevant wiki pages
4. Answer from the wiki with citations to page paths
5. If the answer creates durable value, propose filing it back into the wiki

### Standing Watch

When running a recurring 24/7 topic check:

1. Read `RESOLVER.md` and load `skills/standing-watch/SKILL.md`
2. Compare the current wiki baseline and previous `wiki/history/standing-watch.md` decisions against newly inspected sources
3. Decide `update`, `no_change`, `needs_review`, or `failed` from evidence quality and baseline delta
4. Include the required `standing_goal_decision`, `delta_score`, `new_source_count`, and `next_check_hint` marker lines in the result summary
5. Update durable pages only when there is meaningful new evidence; otherwise return a compact no-change result
6. Let MoonTown schedule and supervise the loop; MoonBook owns the book-local baseline decision and durable state

### Marketing

When updating the marketing projection:

1. Read `RESOLVER.md` and load `skills/wiki-marketing/SKILL.md`
2. Pick the buyer, name the pain, make a promise, explain differentiation, show proof, handle objections, and write a conversion path
3. Write product copy into `raw/bootstrap/marketing-brief.md` for drafts or `wiki/synthesis/marketing.md` for promoted positioning
4. Treat `wiki/` as the detailed source of truth and the generated marketing page as the compressed presentation layer
5. Keep claims accurate, but rewrite them into seller-facing product language
6. Do not hard-code sales claims in renderer code; improve the brief and skill instead

### Course

When updating the educational course projection:

1. Read `RESOLVER.md` and load `skills/wiki-course/SKILL.md`
2. Treat the course as a teaching surface, not as the canonical source of truth
3. Use module-based explanation, plain language, and interactive checkpoints to explain how the workspace works
4. Keep the course educational and procedural; do not collapse it into marketing or operator journaling

### Lint

Periodically check for:

- orphan pages
- stale claims
- contradictions across pages
- missing entity or concept pages
- weak cross-references

## Conventions

- Prefer one concept or entity per page
- Use markdown links between related pages
- Do not delete user-authored raw sources
- Keep the wiki cumulative and revision-oriented, not chatty
