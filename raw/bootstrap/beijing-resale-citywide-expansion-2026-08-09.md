# Beijing resale citywide district expansion — 2026-08-09

## Trigger

The Haidian correction showed that the first search was not district-complete. This pass repeated district- and submarket-scoped portal searches across all Beijing districts, including the five districts that previously had no records.

## Admission rule

- Admit a community or explicitly named phase only when an inspected property-portal page reports at least one physical build/completion year of 2016 or later.
- Keep the 2016 threshold inclusive.
- When a portal reports both older and qualifying years, preserve all years, put only 2016-or-later years in `qualifying_completion_years`, and put every earlier year in `excluded_completion_years`.
- Do not use decoration, renovation, opening, handover, listing, or property-certificate dates.
- Do not infer that every building qualifies from a listing-index observation.
- Exclude commercial-only entries and phase aliases that would duplicate the same observed property.

## Result

The pass added 64 candidates and revised two existing cross-portal year records. Dataset version 1.2.0 contains 115 candidates across all 16 Beijing districts.

| District | Added | Version 1.2 total |
| --- | ---: | ---: |
| 东城 | 2 | 2 |
| 西城 | 1 | 1 |
| 朝阳 | 6 | 11 |
| 海淀 | 0 | 15 |
| 丰台 | 5 | 12 |
| 石景山 | 6 | 7 |
| 门头沟 | 5 | 5 |
| 房山 | 5 | 6 |
| 通州 | 4 | 6 |
| 顺义 | 6 | 9 |
| 昌平 | 8 | 16 |
| 大兴 | 8 | 14 |
| 怀柔 | 1 | 1 |
| 平谷 | 2 | 2 |
| 密云 | 5 | 7 |
| 延庆 | 0; 1 record revised | 1 |

## Inspected portal indexes

- 东城: [王府井](https://www.anjuke.com/beijing/ershoufang/wangfujing/), [东直门外](https://www.anjuke.com/beijing/ershoufang/dongzhimenwai/b25/)
- 西城: [宣武门](https://www.anjuke.com/beijing/ershoufang/xuanwumen/m11293/)
- 门头沟: [区级市场页](https://chibishi.anjuke.com/market/mentougou/)
- 怀柔: [府前龙樾小区页](https://www.anjuke.com/beijing/cm1872143/)
- 平谷: [滨河路](https://www.anjuke.com/beijing/ershoufang/binhelu/a11895/)
- 石景山: [古城路](https://www.anjuke.com/beijing/ershoufang/guchenglu/a11891/)
- 房山: [长阳](https://www.anjuke.com/beijing/ershoufang/changyangbj/)
- 顺义: [石门](https://www.anjuke.com/beijing/ershoufang/bjsm/b24/), [中央别墅区](https://www.anjuke.com/beijing/ershoufang/zhongyangbsq/a11889/)
- 密云: [密云水库别墅](https://www.anjuke.com/beijing/ershoufang/miyunshuikubies/b23/)
- 大兴: [京开高速](https://www.anjuke.com/beijing/ershoufang/jingkaigaosu/m11292/), [瀛海](https://www.anjuke.com/beijing/ershoufang/bjyhz/b24/)
- 昌平: [区级索引](https://www.anjuke.com/beijing/ershoufang/changping/), [沙河](https://www.anjuke.com/beijing/ershoufang/shahe/), [回龙观](https://www.anjuke.com/beijing/ershoufang/huilongguan/)
- 朝阳: [豆各庄](https://www.anjuke.com/beijing/ershoufang/dougezhuang/), [朝阳公园](https://www.anjuke.com/beijing/ershoufang/chaoyanggongyuan/m11298/), [惠新里](https://www.anjuke.com/bj/ershoufang/huixl/)
- 丰台: [云岗](https://www.anjuke.com/bj/ershoufang/yungang/), [看丹桥](https://www.anjuke.com/beijing/ershoufang/bjkdq/m11295/)
- 通州: [通州周边](https://www.anjuke.com/beijing/ershoufang/tongzhouzhoubian/b25/)
- 延庆: [延庆城区市场页](https://beijing.anjuke.com/market/yanqing-q-yanqingchengqu/)

## Cross-portal revisions

- `台湖银河湾`: the existing 5i5j observation reported 2017; the inspected Anjuke index also reported 2016. The canonical reported and qualifying year sets are now `[2016, 2017]`.
- `城建万科城`: the existing 5i5j observation reported 2019; the inspected Anjuke market page reported 2015, 2018, and 2019. The record now admits only 2018 and 2019 and explicitly excludes 2015.

## Map method and boundary

Named OpenStreetMap/Nominatim community matches are stored as `community-poi`. Portal candidates that did not resolve to a safe named public feature use a transparent `submarket-centroid` approximation. No map point represents a parcel, entrance, building, or the exact qualifying-year cohort.

## Review boundary

This is still a commercial-portal discovery inventory, not an official building archive and not a claim of exhaustive resale supply. Exact building numbers and authoritative completion records remain required before admitting individual houses.
