---
moonbook_type: source
title: "昌平产业地图与供应商中标记录"
summary: "按供应商地址反查全国公告，分开显示公告事实与一人服务假说。"
review_status: pending-review
source_quality: partial
tags: [source, industry, evidence]
updated_at: 1797685070000
---

# 昌平产业地图

- Raw source: [Changping industry dataset v1](../../raw/domains/industry/changping-suppliers/v1/data.json)

进入 MoonProp 的「产业」页，或在部署根目录打开 `?mode=industry`。选择半导体或算电协同，点片区标记可筛选公告。点公告标题复查原文，展开「一人服务假说」可查看同一证据下的不同推断、替代与反证。算电包含算电协同、算电融合等直接表述以及数据中心等计算设施的供配电、储能、液冷等标的。普通机房 IT、通用仪器和常规电网采购不纳入。

[版本与摘要](../../raw/domains/industry/changping-suppliers/v1/manifest.json) · [来源与覆盖](../../raw/domains/industry/changping-suppliers/v1/provenance.json) · [格式](../../schemas/industry-atlas.v1.schema.json) · [研究架构](https://github.com/vectie/moontown/blob/main/docs/project/industry-research.md)

## 截至 2026-12-19 的公开样本

| 公告中的供应商 | 采购人及标的 | 片区示意 |
| --- | --- | --- |
| 北京芯微诺达科技有限公司 | [中科院半导体研究所采购刻蚀系统](https://www.ccgp.gov.cn/cggg/zygg/zbgg/202512/t20251222_25967849.htm) | 科技园区永安路 |
| 同一供应商 | [中科院高能物理研究所采购薄膜沉积及刻蚀系统](https://www.ccgp.gov.cn/cggg/zygg/zbgg/202511/t20251110_25667669.htm) | 科技园区永安路 |
| 慧创（北京）仪器设备有限公司 | [中科院微电子研究所采购半导体微区扫描显微镜](https://www.ccgp.gov.cn/cggg/zygg/zbgg/202606/t20260618_26773655.htm) | 未来科学城 |
| 北京盈发科贸发展有限公司 | [北京理工大学采购宽禁带半导体单晶制备系统](https://www.ccgp.gov.cn/cggg/zygg/zbgg/202512/t20251207_25877360.htm) | 龙域北街 |

四份均来自中国政府采购网的人工核对摘录。地址字段仅用于归区，地图采用三个近似片区锚点，不能推断厂址、产品产地和安装地点。无法细分片区的记录只列在侧栏。算电结合未找到合格样本。对全国公共资源交易平台的自动检索有地域及版式偏差，不能把空白等同于无市场。

研究站三轮使用的主公告集中在同一供应商。缺少小微企业身份、独立购买服务的权限、服务实付及复购凭证。价格、返工工时和结余是模拟值。见[待核事项](../reviews/pending.md)。

## 复核与发布

```sh
moon run tools/datasets --target js -- industry inspect "$ROOT/industry-3.json"
moon run tools/datasets --target js -- industry validate
moon run tools/datasets --target js -- industry sync-app
tools/water-map/run.sh build
tools/water-map/run.sh verify
python3 -m http.server 18764 --bind 127.0.0.1 --directory dist
```

`inspect` 仅读候选并给出摘要。复核新候选来源、角色、文本与隐私后，按版本保存 `data.json`、`manifest.json` 和 `provenance.json`，同时更新注册表及工具内的版本目录。`sync-app` 只投影核对过摘要的正式版本。原始网页、研究站目录和模型回执留在本机。
