# Beijing resale-community build-year source scan

- Captured: 2026-08-09
- Scope: Beijing municipality only
- Rule: physical building completion year must be 2016 or later; 2016 is included
- Unit of collection: community, named phase, or a community containing an observed qualifying-year building
- Explicitly excluded: individual house identity, price, decoration, renovation, opening, handover, listing, and property-certificate dates

## Sources inspected

1. Anjuke Beijing community pages (`beijing.anjuke.com/community/view/*`)
   supplied reported `竣工时间`, district, submarket, address, and property type.
2. 5i5j Beijing resale index pages (`bj.5i5j.com/ershou/*`) supplied
   listing-index `约YYYY年建` observations and an independent 2016 observation
   for 昌平绿地中央广场.

The source pages state that portal information is advisory and should be
confirmed with property or building records. The canonical data therefore
uses `portal-reported` and `cross-portal-supported`, never `officially-verified`.

## Query angles

- Portal inventory and filter checks: 北京二手房、楼龄10年以内、竣工时间
- Anjuke year searches: 2016 through 2024, first citywide and then by Beijing district
- 5i5j year searches: 2017 through 2020 plus district, subway, and submarket indexes
- Mixed-year checks: exact searches for communities reporting both pre-2016 and post-2016 years
- False-lead pruning: removed pages labeled 北京周边, including 保定、廊坊、唐山、烟台、威海 and 秦皇岛
- Property-type pruning: removed office-only and commercial-only entries such as 世界侨商中心、保利大都汇 and 恒大领寓

## Result

- 36 candidate communities or named phases
- 10 Beijing districts
- qualifying reported years from 2016 through 2023
- 7 mixed-year communities where only the 2016-or-later cohorts qualify
- 9 community candidates supported only by a qualifying building year observed in a listing index
- 1 cross-portal-supported candidate: 绿地中央广场(昌平), with a 2016 cohort

## Mixed-year handling

Mixed-year communities are not flattened. For example:

- 今日草桥小区: include 2016 and 2019 cohorts; exclude 2015
- 怡和世家: include 2016; exclude 2008 and 2015
- 青荷里晨风园二期: include 2018, 2019, and 2020; exclude 2015

The inspected source pages do not identify the exact building numbers for
these cohorts. That gap is preserved as `mixed-years-building-map-unresolved`.

## Canonical result

- `raw/domains/real-estate/beijing-resale-communities/v1/data.json`
- `schemas/real-estate-resale-community.v1.schema.json`

This packet is the immutable research trail for version 1.0.0. Later runs
should append new source packets rather than rewriting the observed search history.
