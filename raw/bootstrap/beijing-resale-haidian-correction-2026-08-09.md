# Beijing resale-community Haidian correction

- Captured: 2026-08-09
- Trigger: the initial citywide indexed search produced zero Haidian records
- Rule: physical building completion year must be 2016 or later; 2016 is included
- Result: 15 Haidian community or named-phase candidates added to version 1.1.0
- Boundary: district-audited expansion, not a complete Haidian census

## Correction method

The first collection depended on Beijing-wide indexed search results. That
method was not district-complete and silently omitted Haidian. The correction
used Haidian-scoped community indexes, exact community-name searches, and
individual portal community pages. A record was admitted only when the source
reported a qualifying physical completion or build year.

Opening, handover, decoration, renovation, listing, and certificate dates were
not accepted as completion-year evidence. `海淀绿地中央广场` was rejected:
although unstructured page text mentioned newer years, its structured portal
fields reported an office property with a 2010 completion year. `幸福里(海淀)`
was not counted separately from `海淀·幸福里` because the inspected pages may
represent an alias or overlapping phase scope.

## Added Haidian candidates

| Candidate | Reported completion/build years | Treatment |
| --- | --- | --- |
| 颐丰庄园(东区别墅) | 2016 | named east phase only |
| 颐丰庄园(西区) | 2016 | named west phase only |
| 安河家园一里 | 2018, 2020 | named phase only |
| 安河家园二里 | 2018, 2020 | named phase only |
| 金玉府 | 2017 | whole reported community |
| 凤仪佳苑六里 | 2012, 2019 | include 2019; exclude 2012; buildings unresolved |
| 芳怡园 | 2019 | whole reported community |
| 合景映月台 | 2016 | whole reported community |
| 海淀·幸福里 | 2023 | canonicalized once; possible alias not duplicated |
| 海淀上郡 | 2021, 2022 | all reported cohorts qualify |
| 强佑府学上院 | 2019 | structured date `2019-06-30` reduced to year |
| 琨御府(公寓住宅) | 2018 | residential portal entry only |
| 首创天阅西山 | 2017 | community-level portal year |
| 世茂西山龙胤 | 2022 | listing-observed candidate |
| 山屿西山著 | 2021 | listing-observed candidate |

## Source families

- Anjuke Beijing community pages and Haidian resale indexes
- 楼盘网 Beijing resale-community page for 首创天阅西山
- OpenStreetMap Nominatim for Haidian orientation points

All commercial-portal build years remain review-gated. The map points orient
the user; they are not parcels, entrances, buildings, or qualifying-cohort
boundaries.
