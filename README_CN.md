<img align="right" src="assets/moonprop.svg" width="88" height="88" alt="MoonProp" />

# MoonProp Executable Book

[English](README.md) | [Product Contract](docs/PRODUCT_CONTRACT.md)

MoonProp 记录产业如何变化。打开[变迁记录](dist/index.html)，从一个项目追到历次披露、原文和厂区。当前从国内半导体开始，覆盖产品、工厂、协作和技术演化。MoonBook 保存资料与判断，MoonTown 经 MoonFind 开展研究。参见[回放与追加记录](docs/project/industry-history.md)。

从[晶圆厂地图](dist/semiconductors/index.html#fabs)和[产业链](dist/semiconductors/index.html#paths)也能进入研究资料。[北京地图](dist/map.html)保留水系、新房、二手小区和昌平产业。北京地图需要通过本地 HTTP 服务打开。

## 权属与目录结构

- `raw/domains/`：不可变、带版本号的规范数据集。
- `schemas/`：机器可读的数据契约。
- `wiki/`：持续维护的知识内容、来源追溯、声明条目和审核状态。
- `tools/`：可供 MoonClaw 或人工直接运行的确定性接口。
- `tools/moonbook-db/`：可重建的 PostgreSQL 查询与缓存投影。
- `main/` 与 `public/`：MoonBit/Rabbita 交互浏览应用及其 Leaflet 适配层。
- `dist/`：构建生成的应用产物。

MoonBook 掌握持久化的事实数据，MoonClaw 作为受限执行运行时启用。MoonDesk 负责消费本书或后续的展示包，不持有底层数据集。

## 数据命令

```sh
tools/water-data/run.sh validate
tools/water-data/run.sh summary
tools/water-data/run.sh query 北运河
tools/water-data/run.sh sync-app
tools/water-data/run.sh materialize

tools/property-data/run.sh validate
tools/property-data/run.sh summary
tools/property-data/run.sh query 海淀
tools/property-data/run.sh sync-app
tools/property-data/run.sh materialize

tools/resale-data/run.sh validate
tools/resale-data/run.sh enrich
tools/resale-data/run.sh sync-app

tools/moonbook-db/run.sh bootstrap
tools/moonbook-db/run.sh query-properties 北京城建
```

水系规范数据集位于 `raw/domains/water/beijing-sixth-ring/v1/data.json`，`public/waterdata.json` 是面向应用的投影副本，二者必须保持一致。新房数据对应位于 `raw/domains/real-estate/beijing-new-homes/v1/data.json`，投影到 `public/propertydata.json`。二手房小区建成年份候选数据位于 `raw/domains/real-estate/beijing-resale-communities/v1/data.json`，投影到 `public/resaledata.json`。

## 应用命令

```sh
tools/water-map/run.sh check
tools/water-map/run.sh test
tools/water-map/run.sh build
tools/water-map/run.sh dev
tools/water-map/run.sh pet
```

执行 `pet` 会在 `http://127.0.0.1:4178` 构建并启动浏览应用，同时启用只读 MoonClaw 助手小爪，按 MoonBook keeper 查询策略路由问题。该命令启动并守护完整的本地依赖链：PostgreSQL 投影、MoonGate 模型路由、MoonClaw Cowork 以及 MoonPet 桥接服务。结构化地图问题走定制的 `skills/moonbook-keeper-query/SKILL.md`、带版本的结果缓存和受限 keeper 工作池。更宽泛的问题沿用常规 wiki-query 路径。关于本地检出覆盖、回环端口和可选令牌配置，可查看 `tools/moonpet/README.md`。

北京地图由 MoonBit 拉取并校验公共投影文件，再将通过校验的 JSON 交给 Leaflet 适配层。首页会将旧地图链接中的参数转交给 `map.html`。

- `?q=湖` 恢复实时搜索。
- `?water=qinghe` 打开指定水体详情。
- 两个参数可以组合使用，支持浏览器前进与后退。
- `?mode=property` 打开新房筛选视图。
- `?mode=resale` 打开 2016 年及以后建成的二手房小区地图。
- `property`、`pq`、`district`、`min_area`、`max_total` 与 `evidence` 参数在 URL 中保留房产检索状态。

新房视图定位为候选浏览器，而非推荐引擎，界面展示带日期的声明及可见的证据状态。1.4 版本收录分布在 11 个行政区的 34 个候选项目，每条记录依据保留的百度地图 POI 结果定位，源坐标转换为 WGS84 后，在共享的百度普通地图底图上绘制半透明覆盖圈。覆盖圈颜色对应申报开盘年份，未开盘项目采用专属粉色标记。覆盖圈是 180 米视觉半径，并非地块边界。每个项目附带结构化调研档案，涵盖项目概况、土地规划、交通通达、产品形态、时间线、实地观察、风险点及后续核验步骤。尚未确认的规划字段会明确标为待定。实时房源接入、推荐评分、用户体系和保存搜索属于后续平台域。

二手房视图绘制覆盖北京全部 16 个行政区的 115 个修正后小区或分期候选（仍非穷尽名单，其中包含海淀区专项核查的 15 个条目）。标记颜色对应最早符合条件的建成年份，双环表示同一小区还存在更早年份的已报告楼栋。地图点位仅作方位参考，界面会区分小区或地址中心点与道路、关联地点、地标、村庄或板块近似点。

## 应用代码结构

- `main/app_state.mbt`：加载、路由、选中以及状态更新与副作用逻辑。
- `main/search.mbt`：标准化检索域规则。
- `main/property_data.mbt`：新房数据契约与区间交集筛选逻辑。
- `main/resale_data.mbt`：二手房建成年份与混合楼龄契约。
- `main/trace.mbt`：确定性且防环路的水系网络遍历。
- `main/main.mbt`：无障碍 Rabbita 视图。
- `public/mapglue.js`：纯 Leaflet 渲染与浏览器桥接。
- `main/*_wbtest.mbt`：领域模型、解码、路由、搜索与遍历测试。

## MoonBook 命令

在 MoonBook 仓库目录中运行：

```sh
moon run cmd/main -- wiki lint /absolute/path/to/moonprop
moon run cmd/main -- wiki state /absolute/path/to/moonprop
moon run cmd/main -- wiki bundle /absolute/path/to/moonprop
moon run cmd/main -- build /absolute/path/to/moonprop
```
