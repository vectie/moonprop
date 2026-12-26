# 国内半导体产业链研究快照

2026 年 12 月 20 日。[打开正式地图](../../../public/semiconductors/index.html) · [自主研究](../../../public/semiconductors/index.html#research) · [追查新线索](../../../public/semiconductors/index.html#research/leads)

MoonProp 的 [v1 底图](../../../raw/domains/industry/cn-semiconductors/v1/manifest.json)保留初始口径。MoonTown 从图中选题，经 MoonFind 读取披露、发现新名字和交叉复核。每轮写入 [研究记录](research.json)。[另行复核的关系](reviewed.json)加入企业页与产业链路径。地图可离线使用，打开原始披露需联网。昌平数据集独立保留。

## 晶圆厂地图

[全国](index.html#fabs) · [长三角](index.html#fabs/yrd) · [珠三角](index.html#fabs/prd)

[硅基笔记的原图](fab-atlas-2026.png)按行转录成[独立数据集](../../../raw/domains/industry/cn-wafer-fabs/v1/data.json)。27 城 76 条记录包含多期、多个尺寸及关联企业。选择尺寸时，一条多尺寸记录可分别命中不同的尺寸筛选，每次只计一条。形状沿用原图的厂况，短横线表示原图只标业务方向。点位采用城市行政中心，区域气泡汇总该区筛选结果。相同简称可跳转企业页，厂址、投产及型号供货仍需独立核实。

[来源清单](../../../raw/domains/industry/cn-wafer-fabs/v1/provenance.json)记录原图及 DataV 文件的摘要。预览只加载当前视图的 SVG，点击原图才加载 PNG。三个视图使用同一组等积圆锥投影标准纬线，分别设置中心和比例尺。

在仓库根目录运行 `node docs/project/cn-semiconductors/verify.mjs` 离线检查数据、筛选和路径。运行 `node docs/project/cn-semiconductors/build-fabs.mjs --write` 重建坐标及静态资源版本。要一并重建底图，在命令末尾加上缓存目录，按来源清单的原文件名存放 100000、320000、330000、340000、440000 的五个 `_full.json` 文件。最后运行 `tools/water-map/run.sh build` 和 `tools/water-map/run.sh verify`。

### 自主核实

[逐厂核实](index.html#fabs/review) · [增补线索](index.html#fabs/leads) · [检索记录](index.html#fabs/traces) · [按轮留存的原始记录](fab-research.json)

[MoonTown](../../../../moontown/docs/project/semiconductor-research.md#晶圆厂地图核实) 从原图和供需图选择查询对象，通过 MoonFind 沿上下游追查。每个字段保留原文、页码或网页、日期和来源。逐厂核实按原图行号计数。图外项目与不同期次仍需去重。原图状态保持原样，项目选址、设计产能、首片下线都不能证明实际量产。

截至 2026-12-27 第 38 轮，76 条中 41 条有字段证据。厂址或选址 13 条、产线 26 条、产能 26 条、工艺 21 条、进度 25 条，五项均有证据的 5 条。其余 35 条可在「待补证」按原因追查。地图仍按城市定位。[项目选址与投产复查](../../../wiki/queries/cn-semiconductors.md#项目选址与投产复查)保留分期与口径差异。[发布机构与原文复读](../../../wiki/queries/cn-semiconductors.md#发布机构与原文复读)记录入口来源和独有增量。[研究宿主对照试验](../../../wiki/queries/cn-semiconductors.md#研究宿主对照试验)逐轮对照在用版和候选版各自补齐的字段。[方法试验](../../../wiki/queries/cn-semiconductors.md#连续零收益后的方法试验)区分新程序取得的芯恩工程选址与复读补齐的鹏新旭工艺。检索路径只说明用什么问题找到材料。查环保验收时返回的工程中标文件仍按工程资料解读。

[研究改进](../../../public/semiconductors/index.html#fabs/traces?field=研究改进)按轮显示 MoonFind 诊断、选源或开发决策、MoonBit 版本及独立补证。展开后可对照同一轮其他路径的首次补证，直达原图记录。保留[第 9 至 11 轮采集器测试](../../../wiki/queries/cn-semiconductors.md#未覆盖记录与采集器复查)和[第 12 轮起的回评](../../../wiki/queries/cn-semiconductors.md#研究改进与独立补证)。页数按正文摘要与物理页码去重。只要原文出现别名就可以送审，研究员确认字段归属后才增加覆盖。

MoonTown 调用 `node docs/project/cn-semiconductors/build-fabs.mjs --publish /absolute/path/to/fabs.json` 发布，逐页核对新增轮次的正文摘要和引文，生成进入核实视图才加载的 `fab-study.js`。保有完整 MoonFind 缓存时，用 `--audit` 替换 `--publish` 可复查全部轮次。发布后重建、校验静态站点。

## 阅读顺序

- [单品协作网络](../../../public/semiconductors/index.html#product)展示 MoonTown 自主选取的天德钰 JD79657。点企业查相邻关系，点[下游应用](../../../public/semiconductors/index.html#product/5)等环节查看问题、检索失败、替代来源和原文。型号证据单列。虚线只说明企业或品类的往来。逐条核对区保留不能按上下游列顺序画出的关系。

- [项目查证](../../../public/semiconductors/index.html#product/lookup)可展开查看 MoonFind 自拟的检查、程序版本、附件和待核扫描片段。[独立试跑](inspection-runs.json)记录原件摘要和页码。复核净命中是本次所选正例命中数减去反例误选数。OCR 待核、接口索引及失败测试均不作引文。[人工补充入口](references.json)只提供检索起点。[两份批复和设备预算](../../../wiki/queries/cn-semiconductors.md)逐项区分自动摘录和人工翻页核对。
- [跨站查证](../../../public/semiconductors/index.html#product/lookup)保留搜索词、读取状态和原件。第 11 轮从完整料号找到 E027A10 图纸，后续追到测量设备和模组验证条件。拒绝访问的目录和页眉识别线索不作为直接关系。第 21 至 25 轮可展开「采集器」查看当轮采用的程序、正反例和回退记录。第 26 轮起，站内查证可展开 MoonFind · MoonBit 查看实际编译的源码和回归样例。[独立运行记录](collector-runs.json)保留初次生成、补漏修订和禁用编程服务后复用的查询、版本及原件摘要。子页命中数按当前查询词计算，实际引文另列。生产现场证据的适用范围见[核查记录](../../../wiki/queries/cn-semiconductors.md)。

- [全链关系](../../../public/semiconductors/index.html#matrix)按供给方和使用方角色查具体企业对。[2025 年末](../../../public/semiconductors/index.html#matrix/year)限制到交易方表中报告期末相同的行。跨期、跨企业、跨产品的记录不得直接相乘、相除或相加。
- [产业链](../../../public/semiconductors/index.html#paths)给出 13 组有来源的局部关系。箭头按供给方到采购方、服务使用方或验证方绘制。可能有多家供应商分别服务同一客户。图中没有把它们互相连起来。实线覆盖历史客户或交易披露。虚线展示协议或验证，状态以原文日期为准。
- [环节与配套](../../../public/semiconductors/index.html#roles)按 9 组 49 个工作环节检索。企业可扮演多个角色。上下游提示是通用分工，点企业后单独核验实际交易。对材料牌号、工艺、产线、价格、认证、生产地点未知的部分保留空白。
- [区域样本](../../../public/semiconductors/index.html#regions)采用 19 份地方报道、项目名录、规划等，链接到相关企业供追查。企业登记地址仅保留省级信息。当地规划、在建工程、现场验证和产线量产分开理解。
- [探索缺口](../../../public/semiconductors/index.html#gaps)保留 MoonTown 两轮对话结果、失联主体、样本范围和导出表。另见[研究笔记](../../../wiki/queries/cn-semiconductors.md)。

## 自主研读与实际建设核对

第 33 轮之后，MoonTown 向 MoonFind 发送 `{"kind":"自主研读","subject":"JD79657"}`。本轮承接存量复查提出的项目和问题。早期曾用外部检索接口比对可发现性，正式运行的检索记录中没有外部结果接力。MoonFind 自行从搜狗取得公示标题，转到属地政府环评公示、附件及扬州市生态环境局批复。[项目核对](../../../wiki/queries/cn-semiconductors.md#jd79657-项目环评与实装核对)列明依据和待查的竣工验收资料。

- 打开[设备明细](../../../public/semiconductors/index.html#product/inventory)按组核对预算、环评变化量和实装线索。下载[逐项对照](equipment-comparison.csv)及[设计工序](design-process.csv)。未核实的数量不能记作零。
- [研究记录](research.json)的 `product.study.observed` 是按原文位置回查的 46 条记录，包括 20 项设备计划、15 道设计工序、10 项项目范围和 1 条验收要求。它们来自两份原件。设备预算在核读后加入对照。未发现实际装机或现场工序的直接证据。
- `learned` 记录 MoonClaw 生成的 MoonBit 源码、试验和复用，`transfer` 给出对照到上述 46 条的下标。隔离复制已存原件、会话及草稿，禁用新增模型调用后[两次实测](study-replay.json)，先复测旧稿，再复用程序。正式工作区在一次生成超时后自行修订并复用另一版本，得到相同对照结果。覆盖的原文区间从 24 增至 30 条，键值相符从 14 增至 24 条，包括 18 项设备和 6 道工序。旧样本 14 个正例命中 11 个，留出页命中 1 个，另误选 1 个。仍有 22 条键值没有精确重现。编程会话可观察未标注的新资料，独立会话对照也会反馈缺失类别。这组数字只衡量当前批次，不代表其他文档的准确率。

## 单品设备复查

第 32 轮后的[设备明细](../../../public/semiconductors/index.html#product/inventory)把 24 行原始清单、项目进展与公司工艺分开。可下载[拟购设备 CSV](equipment-budget.csv)。本次不增加底图边，也不将项目、机台或工艺自动写入型号关系。

- [首次隔离试验](archive-run.json)使用当时的 329 份缓存，其中 15 份有原 PDF。只传型号，旧关键词摘录模拟命中 0 行。新采集器编译后读回全部明细，在同源的四个其他版本上复用。另在另一张表上读回 14 行，仅检验迁移能力。
- [独立复跑](archive-replication.json)换空目录，只复制 333 份披露对应的索引、缓存、19 份原 PDF 和已暂停的搜索服务标志。无历史摘录、采集器、人工入口、项目计划或复查缓存。首次从生成程序到后续检索约 161 秒，同资料重跑并复用约 7.6 秒，离线回放与第二次报告完全一致。两个报告保留实际程序、测试、引用和检索失败。
- [正式工作区](research.json)的 `product.inventory` 为第三个程序的输出。历史摘录只在取证后用于计算覆盖，`usage.audit` 中全库可识别的 38 行与目标项目的 24 行是两种口径。历史覆盖不包含后来的复查输出。三个程序结果按分组、设备名称规格、单位和数量比较。后续检索的材料和工序结论随自主选词有差异。

## 更新研究记录

[MoonTown 运行说明](../../../../moontown/docs/project/semiconductor-research.md)说明如何续接全图第 27 轮或单品第 27 轮。新会话可从已有企业对转向同页出现的伙伴，继续查产品、工厂、协作和技术演化。双向查证缺一方时保留单方证据。初始矩阵和 CSV 不计后来补充的 7 条原文摘录。

[按资料查](../../../public/semiconductors/index.html#research/sources)按网址汇总环评、招投标、产品目录、客户认证、专利和论文元数据。企业页列出各层最近追查。第 15 至 26 轮发现或复用 47 个扩展资料地址，含前期试读。核对后[排除](excluded.json)六篇作者单位不符的论文和一页招聘信息，另补查一份专利申请公开文本。[可复查目录](origins.json)共 41 个网址。原始检索结果用于复盘，筛去的地址不在资料目录中展示。命中数包含重访与部分相关页面。

在 MoonProp 根目录执行以下操作。project 接收完整的续跑记录，写入本目录和 public。更新来源、排除名单、reviewed.json 或由底图重建时用 sync-app。持续运行时可先复制 dist，在副本上执行 `moon run tools/datasets -- semiconductors preview JOURNAL APP_DIR`，JOURNAL 指向本地研究记录，APP_DIR 为副本的 semiconductors 目录。运行 build 后更新 dist。

```sh
moon run tools/datasets -- semiconductors validate
moon run tools/datasets -- semiconductors sync-app
tools/water-map/run.sh build
tools/water-map/run.sh verify
```

## 底图如何形成

1. MoonFind 的 cn-firms 读取东方财富企业档案，按六位代码及上市日期筛出 5,933 条，其中行业为半导体的 175 条全部纳入采集计划。另加 52 家分类在其他行业的配套和应用企业。其余角色名录来自[同一企业数据源的主营字段](https://datacenter-web.eastmoney.com/api/data/v1/get?reportName=RPT_F10_BASIC_ORGINFO&columns=SECUCODE,SECURITY_NAME_ABBR,ORG_NAME,MAIN_BUSINESS,ORG_WEB,PROVINCE,EM2016,LISTING_DATE&pageSize=10000&filter=%28SECURITY_TYPE_CODE%3D%22058001001%22%29)、业务资料及原始披露。角色为人工研究索引，不能证明获得某家厂商的供货资格。企业可能更名、退市或有多项业务。
2. MoonFind 的 cn-chain 从同花顺经营分析页面读取主要客户和供应商。220 家页面成功，含 1,069 个企业与报告期组合。7 家重试后仍未读全，见 [summary.json](summary.json)。失败通常由个别期间明细缺失或标签数量不一致导致。读取完整仅指通过页面解析，披露本身有筛选也有缺期。
3. [extract.json](extract.json)保留脱敏后的字段、查询链接和版本号。按全称、标点标准化及少量明确简称匹配，企业历史简称和别名见 [build.mjs](build.mjs)。组合披露、疑似被截断的名称、许多外文名称、未经确认的简称均保留待核。相似名称不自动合并。部分英文或短代号有误分可能。同名集团与子公司、历史称谓仍可能分开或混用。原始称谓随交易保留。
4. [evidence.mjs](evidence.mjs)逐条补充产品范围、客户名单、协议、验证和区域材料。引用文件年与具体交易期间区分。[cases.json](cases.json)复用 MoonBird 已核的深圳大学 10 项采购以及 MoonProp 旧地图 4 项中标，一律按类型单列，不把高校研究采购外推为量产。未列日期的示例可点进来源查阅。
5. 早期样稿中，MoonTown 用 field.explore 和既有会话引擎运行三位居民、两轮对话。首轮提供采集过程中的 155 条候选关系，次轮加入按其问题补查的问询回复和年报摘录。居民没有阅读全部原始文件。保留 [首轮](round1.json) 与 [复查](round2.json) 结果。图上只使用独立来源建边。研究中的选源、角色整理、问题复查与地图编排有人参与。

## 输出与口径

|文件|用途|
|---|---|
|[entities.csv](../../../public/semiconductors/entities.csv)|全体主体及原文称谓，其中一部分有行业角色。包含外部供应商和其他行业客户。上游和下游数只计交易表和客户材料。|
|[relations.csv](../../../public/semiconductors/relations.csv)|供给方、使用方、披露方、原始称谓、金额与来源。包含同一关系的多期记录和多种材料。|
|[unresolved.csv](../../../public/semiconductors/unresolved.csv)|8,056 条匿名或代号，另有 811 条未映射。不能把不同公司的客户 A 连成一个客户。|
|[gaps.csv](../../../public/semiconductors/gaps.csv)|逐环节的上游需要、使用方、角色索引和缺少具名关系的主体。|

主体对按供给方和使用方的有向组合去重。客户材料可补关系，不等同于一笔交易，两种来源不能重复计入订单。全链矩阵仅含两端都已归类的主体。金额和日期只是各家公开披露，未做回款判断。主营业收入、全部收入、发机、订单和确认销售的口径可能不同。2025 年末统计只包括报告期为 2025-12-31 的交易方表，不含年报文字补充和单独的合同公告。

## 离线复现

在本目录用 Node.js 24 运行 `node build.mjs && node verify.mjs`。脚本使用本地快照重建 atlas.js、统计及四个 CSV。表格和网页均无外部运行依赖。核查 13 条路径的每条边、方向、来源、匿名处理和各表记录数。

本地重建结果可用 `cmp atlas.js ../../../public/semiconductors/atlas.js` 对照正式底图。本目录的 HTML 预览需先重建。collect.mjs、profile-url 和四份采集计划仅记录首版提取过程，重采原始表需要带 cn-firms 与 cn-chain 适配器的采集环境。离线复现使用已归档的 extract.json。自主研究调用 MoonFind 的 cmd/dataset disclosures、discover 和 origins，不依赖首版适配器。
