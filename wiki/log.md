# Log

## [0000-00-00] init | Workspace created

- initialized `raw/`, `wiki/`, `index.md`, `log.md`, and `AGENTS.md`

## [2026-08-08] ingest | Water dataset preserved and materialized

- preserved `public/waterdata.json` as versioned canonical raw data
- added schema, manifest, provenance, checksum, and dataset registry
- validated 39 systems, 16 lakes, 2,841 geometry points, references, and graph
- materialized 55 entity pages without erasing approximation or missing-location flags
- recorded claim-level source gaps in the pending-review queue

## [2026-08-08] architecture | Executable book boundary established

- assigned canonical ownership to MoonBook
- exposed book-owned water-data and water-map tool interfaces
- enabled MoonClaw extension scaffolding for bounded execution
- deferred MoonDesk pack creation until the executable interface is stable
- reserved a separate real-estate domain in the dataset registry

## [2026-08-08] lint | Bootstrap health checks

- initial scaffold pass found `122` missing metadata/index/source-coverage items
- repaired the generated-page metadata contract and full index coverage
- final MoonBook lint result: `0` findings

## [2026-08-08] upgrade | Water explorer stabilized

- made MoonBit the sole application data owner and removed duplicate fetching
- added live search, empty/retry states, URL deep links, and history restoration
- added accessible focus/status behavior and responsive portrait/landscape layouts
- made network traversal deterministic and cycle-safe
- escaped Leaflet-bound dataset text and added restrictive browser headers
- added eight MoonBit regression tests and browser interaction evidence

## [2026-08-08] ingest | Beijing new-home candidates added

- preserved 23 submitted table rows as 22 unique property entities
- normalized the duplicated 北京润府 record to 通州 while preserving both source sections
- added a versioned real-estate schema, manifest, provenance, registry entry, and deterministic tool
- recorded nine partially verified, three unverified, and ten conflicted evidence states
- materialized 22 property pages and added a property claim-lifecycle review gate
- added a MoonBit property mode with district, area, budget, query, and evidence filters
- passed 15 MoonBit tests plus desktop, portrait, and landscape production-build checks

## [2026-08-08] upgrade | Baidu POI locations and glass map

- replaced 22 submarket centroids with preserved Baidu POI results converted to WGS84
- rejected movable detail-page map centers and rebuilt from selected UID-result coordinates
- classified 18 exact/normalized matches, two sales centers, and two ambiguous results
- retained source UID, address, URL, source coordinate, conversion path, and review boundary
- added satellite property mode with evidence-colored translucent 180m covers
- kept every glass cover explicitly separate from cadastral parcel geometry

## [2026-08-08] upgrade | Opening-year glass and developer names

- changed property glass colors from evidence status to submitted opening year
- reserved a unique magenta cover for future or explicitly unopened projects
- retained text year labels and evidence badges so color is not the only signal
- added developer brand attribution and non-duplicating display names to all 22 projects
- advanced the property dataset to version 1.2.0 with checksum-bound projections

## [2026-08-08] ingest | Beijing new-home candidate expansion

- preserved the second submitted packet verbatim and added a deterministic replay script
- added 12 project candidates and revised five existing records, producing 34 projects across 11 districts
- preserved 27 exact/normalized Baidu POI matches, two sales centers, and five ambiguous or related-name results
- normalized 京熙润府 to 房山 while retaining its conflicting source classification and unresolved developer
- treated 朗月和风 as not yet opened pending official evidence and assigned the unique unopened map color
- advanced the property dataset and application projection to version 1.3.0

## [2026-08-08] upgrade | Structured property dossiers

- preserved the supplied 松榆里-style write-up as a review-gated format reference
- added a versioned dossier to all 34 projects with project, planning, access, product, timeline, observation, risk, and next-check sections
- marked unknown planning and product facts as `待补`/`待核` instead of inferring them
- added fact-level evidence labels and a dense, responsive long-form detail layout
- advanced the canonical property dataset and projections to version 1.4.0

## [2026-08-09] ingest | Beijing resale build-year candidates added

- collected 36 community or named-phase candidates across 10 Beijing districts
- applied only the inclusive physical completion-year threshold of 2016
- preserved seven mixed-year communities with older cohorts explicitly excluded
- separated nine listing-observed building-year candidates from community-wide claims
- rejected Beijing-surrounding and commercial-only false leads
- added a versioned schema, manifest, provenance record, registry entry, and review gate

## [2026-08-09] upgrade | Resale communities drawn on the map

- added 36 WGS84 orientation points with per-record location precision
- separated ten address/community centers from 26 approximate road, related-place, landmark, village, or submarket points
- projected the canonical resale dataset to `public/resaledata.json`
- added a third MoonBit explorer mode with year-colored Leaflet pins and click-through detail
- used a double-ring marker and explicit notes wherever pre-2016 cohorts remain in the same community
- kept every point separate from parcel, entrance, building, and qualifying-cohort boundaries
## 2026-08-09 13:00 CST, Haidian resale coverage correction

- Corrected the Beijing resale-community dataset from version 1.0.0 to 1.1.0 after auditing the initial zero-record Haidian omission.
- Added 15 Haidian community or named-phase candidates with explicit 2016-or-later completion/build-year evidence. Total coverage is now 51 candidates across 11 districts.
- Preserved the mixed-year rule for 凤仪佳苑六里: only the 2019 cohort qualifies and exact buildings remain unresolved.
- Added WGS84 orientation points, updated the public-map projection contract, and retained review-gated status and partial-coverage language.

## 2026-08-09 14:00 CST, Citywide resale district expansion

- Repeated the build-year screen district by district after the Haidian omission exposed a citywide collection-method gap.
- Added 64 portal-index candidates and revised two cross-portal year records. Version 1.2.0 now contains 115 candidates across all 16 Beijing districts.
- Preserved 25 mixed-year communities with every pre-2016 cohort excluded and kept 59 listing-observed candidates separate from community-wide claims.
- Added 64 WGS84 orientation points. Unresolved public-map names use explicit submarket-centroid approximations instead of false address precision.
- Retained the building-level verification gate and partial-coverage warning before any individual resale unit can be admitted.

## 2026-12-19 20:59 CST · Ingest Changping supplier awards

- Registered [industry v1](./sources/changping-industry.md) with four reviewed notices and twelve advisory trials. No verified service payments. Kept computer facility energy searches separate from general electricity contracts.
- Verified the packaged district map, industry filters, area selection, source links, trial disclosures and empty state.

## [-1906086772] lint | wiki health check

- findings: `3`

## [-1906065601] lint | wiki health check

- findings: `1`

## 2026-12-19 22:56 CST · Semiconductor supply relationships

- Recorded the [national semiconductor query](./queries/cn-semiconductors.md), a local interactive study, source extracts, role assignments, disclosure gaps and two MoonTown rounds. Reviewed public notices separately from customer lists and amount tables. No change to the canonical Changping dataset.

## 2026-12-19 23:30 CST · National semiconductor atlas and autonomous research

- Registered the v1 [atlas](../raw/domains/industry/cn-semiconductors/v1/manifest.json) and published [research](./queries/cn-semiconductors.md) alongside it. The first 14 waves found 97 matching PDF URLs, 96 absent from baseline edge URLs. Grouped the cited material by text into 28 documents. No investment or commercial trials were started.
- Rechecked four facts across three original filings for the image sensor path. The two accounts of platform cooperation have separate citations. Keep the other findings available for review, including unresolved reads and alternative explanations.

## 2026-12-20 00:03 CST · Semiconductor research across six source types

- Updated [the four-layer study](./queries/cn-semiconductors.md) and follow-up queue after waves 15–26. The two corroborated claims concern the wafer capacity reservation and the identity of a plant operator. Reviewed related project locations, a patent application and a paper topic separately.
- Counts below use 39 distinct cited texts for checked sources and 47 candidate URLs outside the historic filings for discoveries, including early probes. The nine useful additions are the two project notices, two tender notices, a product platform, a company certification update, a patent report, its separately located original and a paper record. Six affiliation mismatches and one recruitment page were removed from the directory. No commercial search was started.

```text
standing_goal_decision: update
delta_score: 68
new_source_count: 9
next_check_hint: normal
checked_sources_count: 39
new_sources_found: 47
accepted_facts_count: 6
rejected_facts_count: 0
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 00:33 CST · JD79657 semiconductor collaboration map

- Recorded [six stages and outstanding questions](./queries/cn-semiconductors.md) from ten product rounds after wave 27. Only the packaging and intended use explicitly name the part. Two distributor links have complementary disclosures from the designer and a module maker. Preserved four unrelated leads in the investigation history and kept the previous transaction matrix unchanged.
- The product journal cites eight distinct texts. Of 25 candidate URLs outside the earlier search results, three new filings support mapped links. One separately inspected display catalogue adds a manual lead. Counts include this extra source. Six findings correspond to the six stage rows.

```text
standing_goal_decision: update
delta_score: 64
new_source_count: 4
next_check_hint: normal
checked_sources_count: 9
new_sources_found: 26
accepted_facts_count: 6
rejected_facts_count: 0
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 01:04 CST · JD79657 cross-site research

- Added [five findings and their limits](./queries/cn-semiconductors.md) from product rounds 11–20. The module drawing names the chip. The optical instrument belongs to the module specification. The production site for this module remains open.
- The 29 questions cite five distinct texts across all routes. Of 14 URLs newly returned relative to earlier rounds, three are cited. The separately counted cross-site attempts include blocked and unmatched URLs. Neither Orient Display's blocked page nor the OCR lead adds a confirmed link.

```text
standing_goal_decision: update
delta_score: 78
new_source_count: 3
next_check_hint: normal
checked_sources_count: 5
new_sources_found: 14
accepted_facts_count: 5
rejected_facts_count: 0
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 01:47 CST · JD79657 collector development and factory evidence

- Updated [five findings and their limits](./queries/cn-semiconductors.md) from product rounds 21–25. Thirteen questions cited eight texts. Of nine URLs newly returned across all routes, five new citations came through resident-written collectors. Reprints used for manual checking do not count as new independent confirmations.
- The map now distinguishes module positioning, visual inspection and process tracking from the still unknown chip bonding station. No new relationship directly identifying the chip was established. Round 22 retained the last working reader after two field misses. Round 25 retained its incumbent when neither revision added coverage.

```text
standing_goal_decision: update
delta_score: 76
new_source_count: 5
next_check_hint: normal
checked_sources_count: 8
new_sources_found: 9
accepted_facts_count: 5
rejected_facts_count: 0
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 02:14 CST · JD79657 site research through round 27

- Added [MoonFind development and replay records](../docs/project/cn-semiconductors/collector-runs.json). The revised MoonBit selector recovered previously uncited process details from retained publisher HTML. A later independent fetch of the Chinese article returned HTTP 403.
- Reviewed [the limits of the new evidence](./queries/cn-semiconductors.md). The Ji’an facility, enterprise process portfolio and Jiangsu project approval are distinct findings. Four questions produced no new model-specific relationship.

```text
standing_goal_decision: update
delta_score: 48
new_source_count: 1
next_check_hint: normal
checked_sources_count: 6
new_sources_found: 2
accepted_facts_count: 3
rejected_facts_count: 0
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 02:55 CST · JD79657 through round 31

- Reviewed [the two Jiangsu approvals separately](./queries/cn-semiconductors.md). A manually supplied local report mentions DN4 for the retrofit. The expansion has a documented Yangzhou address, workshop plan and a 268-unit equipment budget. Neither identifies a JD79657 production batch.
- [Independent runs](../docs/project/cn-semiconductors/inspection-runs.json) returned 14 distinct document URLs, 12 absent from the previous journal. A focused reread recovered wafer-test rows. Manual checks covered the remaining equipment lines in two editions of the same filing. Installation and model attribution remain unsupported.

```text
standing_goal_decision: update
delta_score: 58
new_source_count: 4
next_check_hint: normal
checked_sources_count: 14
new_sources_found: 12
accepted_facts_count: 4
rejected_facts_count: 2
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 03:21 CST · JD79657 archive review after round 32

- Compared [two isolated runs](../docs/project/cn-semiconductors/README.md) with the live archive. All three programs recovered the same 24 budget lines. 11 of those lines had complete matches across earlier excerpts. A separate 14-line schedule served as a transfer test.
- Filed [project progress and company process steps](./queries/cn-semiconductors.md#jd79657-存量复查). Of ten cited document URLs across the runs, five were absent from the previous journal. Repeated editions and mirrors add no independent corroboration. The project reached completion. Equipment-level installation and a JD79657 lot remain open.

```text
standing_goal_decision: update
delta_score: 60
new_source_count: 5
next_check_hint: normal
checked_sources_count: 10
new_sources_found: 5
accepted_facts_count: 6
rejected_facts_count: 2
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 04:01 CST · JD79657 project assessment and equipment comparison

- Checked 12 candidate addresses. Eight returned readable material. The [comparison](./queries/cn-semiconductors.md#jd79657-项目环评与实装核对) uses the district assessment and the municipal approval. The notice and archive search did not supply the acceptance report.
- Compared [24 budget items](../docs/project/cn-semiconductors/equipment-comparison.csv) and [15 design steps](../docs/project/cn-semiconductors/design-process.csv). Kept actual installations and JD79657 batch attribution open. [Two runs without fresh model calls](../docs/project/cn-semiconductors/study-replay.json) reproduced the same field matches as the live study.

```text
standing_goal_decision: update
delta_score: 60
new_source_count: 2
next_check_hint: normal
checked_sources_count: 12
new_sources_found: 8
accepted_facts_count: 46
rejected_facts_count: 0
wiki_pages_changed_count: 3
book_changed: yes
```

## 2026-12-20 06:18 CST · Mainland wafer fab map

- Indexed the supplied FAB ATLAS + 2026 image as a [separate sample](../raw/domains/industry/cn-wafer-fabs/v1/manifest.json). The [map](../public/semiconductors/index.html#fabs) covers 27 cities and 76 source rows, with Yangtze and Pearl River Delta views.
- Kept installation claims and exact site locations pending review. Checked filter counts, city links, multi-size records, source digests and the published bundle.

## 2026-12-20 06:46 CST · Wafer fab evidence

- Published four rounds of [site reviews](../public/semiconductors/index.html#fabs/review). Reopened 66 cached source texts to check 194 excerpts. The 54 excerpts about potential additions still need site and phase matching.
- Kept 50 uncovered rows searchable alongside [queries and read failures](../public/semiconductors/index.html#fabs/traces). Recorded discrepancies and separate production milestones in the [research note](queries/cn-semiconductors.md#晶圆厂地图).

## 2026-12-26 11:09 CST · Wafer projects and operating milestones

- Published [rounds 5 through 8](../public/semiconductors/index.html#fabs/review) with 67 additional checks and 44 excerpts. Six original rows now have a site or project location. Two additional rows gained their first field evidence.
- Checked the journal against cached filings and government packets. Kept environmental planning figures, commissioning and risk production separate in the [comparison](queries/cn-semiconductors.md#项目选址与投产复查). Queued five possible map discrepancies and 48 uncovered rows.

## 2026-12-26 11:54 CST · Unanswered wafer atlas entries

- [Rounds 9 to 11](queries/cn-semiconductors.md#未覆盖记录与采集器复查) added 54 checks and 54 excerpts. Of the original 48 unanswered rows, four gained their first field evidence. Kept 15 excerpts about possible additions separate.
- Published the [MoonFind reader history](../public/semiconductors/index.html#fabs/traces?field=采集器) and links to the rows it helped document. Verified all 292 excerpts against the cached filings or government packets, counting mirrored pages once.

## 2026-12-26 14:27 CST · Wafer atlas experiments and independent evidence

- [Rounds 12–16](queries/cn-semiconductors.md#研究改进与独立补证) added 75 checks and 37 excerpts. Following issuer and project names filled five fields across two original Hefei rows. Of the 76 entries, 42 still need a first field.
- [Research decisions](../public/semiconductors/index.html#fabs/traces?field=研究改进) compare MoonFind's exclusive gains with results from simultaneous research. Two generated interfaces ran against actual disclosures. Across five trials the batch earned no new fields. Verified all 329 excerpts against source documents or government packets and queued outstanding project and phase questions.

## 2026-12-26 22:57 CST · Publisher discovery and rereading wafer fab pages

- [Rounds 17–23](queries/cn-semiconductors.md#发布机构与原文复读) added 59 checks and 58 excerpts. Five original rows gained their first field and 37 remain without evidence. Four rows still have evidence for all five fields.
- [Research decisions](../public/semiconductors/index.html#fabs/traces?field=研究改进) link publishers to their original citations and show gains per site. Rereading one SMIC page with its line labels added four addresses. Other routes added eight fields. The audit covered 387 excerpts. Pending review separates planned projects, pilot lines and operating sites.

## 2026-12-26 23:44 CST · Wafer research method trials

- [Rounds 24–30](queries/cn-semiconductors.md#连续零收益后的方法试验) added 51 checks, 42 distinct documents and 47 excerpts. Forty of 76 entries now have field evidence. Thirty-six still need a first citation.
- [Method trials](../public/semiconductors/index.html#fabs/traces?field=研究改进) show which attempts failed and which brought new evidence. The new program located the planned Qingdao site in an engineering contract. Rereading an existing disclosure added process evidence for Pengxinxu separately.

## 2026-12-27 00:44 CST · Wafer host comparisons

- [Rounds 31–38](queries/cn-semiconductors.md#研究宿主对照试验) added 58 checks, 74 distinct documents and 28 excerpts. 41 of 76 rows have evidence for at least one field. Replaying rounds 34 and 35 excluded two spurious addresses, supplier flow rates and unsupported project schedules.
- [Host comparisons](../public/semiconductors/index.html#fabs/traces?field=研究改进) recorded four failed builds and two live ties. Both candidates were rolled back. Round 38 tried a method revision and fell back to the reviewed program after four failed drafts.
