# Resolver

This file routes tasks to the right skills and context files.

## Routes

- intent: structured-query
  skill: `skills/moonbook-keeper-query/SKILL.md`
  supporting_skills: `skills/wiki-query/SKILL.md`, `skills/claim-audit/SKILL.md`
  load_first: supplied `moonbook.keeper-evidence.v1` packet
- intent: ingest
  skill: `skills/wiki-ingest/SKILL.md`
  supporting_skills: `skills/source-diarize/SKILL.md`, `skills/entity-revise/SKILL.md`, `skills/concept-revise/SKILL.md`, `skills/synthesis-revise/SKILL.md`, `skills/claim-audit/SKILL.md`, `skills/index-maintain/SKILL.md`
  load_first: `wiki/index.md`, `wiki/log.md`, `wiki/synthesis/maintenance-plan.md`
- intent: query
  skill: `skills/wiki-query/SKILL.md`
  supporting_skills: `skills/query-promote/SKILL.md`, `skills/claim-audit/SKILL.md`
  load_first: `wiki/index.md`, `wiki/synthesis/overview.md`, `wiki/synthesis/claims.md`, `wiki/history/journey.md`
- intent: lint
  skill: `skills/wiki-lint/SKILL.md`
  supporting_skills: `skills/contradiction-review/SKILL.md`, `skills/index-maintain/SKILL.md`, `skills/memory-prune/SKILL.md`
  load_first: `wiki/index.md`, `wiki/log.md`, `wiki/synthesis/map.md`, `wiki/history/journey.md`, `keeper/INSIGHTS.md`
- intent: review
  skill: `skills/wiki-review/SKILL.md`
  supporting_skills: `skills/review-decision/SKILL.md`, `skills/contradiction-review/SKILL.md`, `skills/claim-audit/SKILL.md`
  load_first: `wiki/reviews/pending.md`, `wiki/reviews/approved.md`, `wiki/synthesis/evidence.md`
- intent: memory
  skill: `skills/wiki-memory/SKILL.md`
  supporting_skills: `skills/memory-prune/SKILL.md`, `skills/query-promote/SKILL.md`
  load_first: `keeper/MEMORY.md`, `keeper/USER.md`, `keeper/WORKING.md`, `keeper/INSIGHTS.md`
- intent: standing-watch
  skill: `skills/standing-watch/SKILL.md`
  supporting_skills: `skills/source-diarize/SKILL.md`, `skills/claim-audit/SKILL.md`, `skills/synthesis-revise/SKILL.md`, `skills/wiki-memory/SKILL.md`, `skills/wiki-review/SKILL.md`, `skills/query-promote/SKILL.md`
  load_first: `wiki/history/standing-watch.md`, `wiki/index.md`, `wiki/sources/`, `wiki/synthesis/overview.md`, `wiki/synthesis/claims.md`, `wiki/synthesis/evidence.md`, `wiki/reviews/pending.md`
- intent: marketing
  skill: `skills/wiki-marketing/SKILL.md`
  supporting_skills: `skills/wiki-query/SKILL.md`, `skills/synthesis-revise/SKILL.md`, `skills/query-promote/SKILL.md`
  load_first: `wiki/synthesis/overview.md`, `wiki/index.md`, `wiki/synthesis/map.md`, `keeper/INSIGHTS.md`, `site/index.html`
- intent: course
  skill: `skills/wiki-course/SKILL.md`
  supporting_skills: `skills/wiki-query/SKILL.md`, `skills/wiki-marketing/SKILL.md`, `skills/query-promote/SKILL.md`
  load_first: `wiki/index.md`, `wiki/history/journey.md`, `wiki/synthesis/map.md`, `wiki/synthesis/evidence.md`, `site/index.html`
- intent: planbook
  skill: `skills/planbook/SKILL.md`
  supporting_skills: `skills/wiki-memory/SKILL.md`, `skills/wiki-review/SKILL.md`, `skills/index-maintain/SKILL.md`
  load_first: `plans/index.md`, `wiki/planning/index.md`, `wiki/planning/execution-evidence.md`, `wiki/reviews/active-plan-review.md`, `keeper/INSIGHTS.md`
- intent: research-report
  skill: `skills/research-report/SKILL.md`
  supporting_skills: `skills/wiki-ingest/SKILL.md`, `skills/source-diarize/SKILL.md`, `skills/synthesis-revise/SKILL.md`, `skills/claim-audit/SKILL.md`, `skills/wiki-marketing/SKILL.md`
  load_first: `raw/bootstrap/research-question.md`, `raw/bootstrap/source-screen.md`, `raw/bootstrap/evidence-matrix.md`, `raw/bootstrap/synthesis-brief.md`, `raw/bootstrap/deep-report.md`, `raw/bootstrap/marketing-brief.md`, `wiki/index.md`, `wiki/synthesis/overview.md`, `wiki/synthesis/map.md`
- intent: document-reverse-engineer
  skill: `skills/document-reverse-engineer/SKILL.md`
  supporting_skills: `skills/synthesis-revise/SKILL.md`, `skills/claim-audit/SKILL.md`, `skills/wiki-memory/SKILL.md`, `skills/wiki-review/SKILL.md`
  load_first: `raw/`, `raw/bootstrap/source-document.md`, `raw/bootstrap/document-deconstruction.md`, `raw/bootstrap/argument-map.md`, `raw/bootstrap/style-profile.md`, `raw/bootstrap/improvement-plan.md`, `wiki/index.md`, `wiki/synthesis/overview.md`, `wiki/synthesis/map.md`, `keeper/MEMORY.md`, `keeper/USER.md`
