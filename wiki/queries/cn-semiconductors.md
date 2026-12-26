---
moonbook_type: query
title: "国内半导体产业链可以追到哪一层"
summary: "按供需双方、配套工作与年份复查，区分企业往来、具体产品、协议和验证。"
review_status: pending-review
source_quality: partial
tags: [query, industry, semiconductor]
updated_at: 1798297062000
---

# 国内半导体产业链可以追到哪一层

[打开产业链](../../public/semiconductors/index.html) · [全链关系](../../public/semiconductors/index.html#matrix) · [数据和方法](../../docs/project/cn-semiconductors/README.md)

2026-12-20。保留上海分布与昌平研究作历史参照。这次从大陆的生产、研发和需求出发，保留境外设备、材料、客户等实际依赖，不按注册地或企业规模筛掉伙伴。研究暂时不选创业项目。

## 晶圆厂地图

[全国](../../public/semiconductors/index.html#fabs)可以展开[长三角](../../public/semiconductors/index.html#fabs/yrd)和[珠三角](../../public/semiconductors/index.html#fabs/prd)。按产品方向、尺寸和原图状态筛选，点城市看明细。

[硅基笔记 FAB ATLAS + 2026](../../public/semiconductors/fab-atlas-2026.png)只列举部分工厂。按图中原始条目转录，27 城 76 条，长三角 27 条、珠三角 16 条。分期、合列的厂区和关联企业均保留原图口径，不能据此统计独立厂数或产能。点位取城市中心，边界与坐标见[数据来源](../../raw/domains/industry/cn-wafer-fabs/v1/provenance.json)。厂况待逐条核实，不据此推断 JD79657 的生产关系。

截至 2026-12-20，MoonTown 经 MoonFind 完成 4 轮、[133 次检索与复读](../../public/semiconductors/index.html#fabs/traces)。[逐厂核实](../../public/semiconductors/index.html#fabs/review)中有 26 条至少一个字段有引文，50 条待补证。仅 3 条有厂址或项目选址证据。另有 54 段[图外线索](../../public/semiconductors/index.html#fabs/leads)，同一厂区或项目可能占多段。

- [燕东微 2025 年报第 16 页](https://static.cninfo.com.cn/finalpage/2026-04-29/1225238474.PDF#page=16)将四川的 6 英寸线与北京的 8、12 英寸线分开。原图北京一行并列的 6、8 英寸不能一并归给北京厂区。
- [士兰微 2026 半年报第 11 页](https://static.cninfo.com.cn/finalpage/2026-08-25/1225497134.PDF#page=11)披露厦门士兰集宏的 8 英寸碳化硅线已批量生产，月产能 5,000 片。另见[2025 年报第 13 页](https://static.cninfo.com.cn/finalpage/2026-04-25/1225189603.PDF#page=13)士兰明镓的 6 英寸线，分开记录。
- 沿柏诚股份的披露查到长飞先进，再读[长飞光纤 2025 年报第 24 页](https://static.cninfo.com.cn/finalpage/2026-03-28/1225048080.PDF#page=24)。武汉基地在 2025 年 5 月首片晶圆下线，量产进度待查。

### 项目选址与投产复查

2026-12-26 第 5 至 8 轮新增 67 次检索和复读，44 条摘录中有 15 条涉及图外项目或分期。累计 200 次、142 份不同材料、238 条摘录。原图 76 条中有 28 条至少一个字段有依据，6 条有地址或选址。五个维度都出现引文的有北电集成、芯业时代、润西和安意法。进度包括拟建和批复，不能把这四条都列为已投产。

- **重庆润西**。[环评受理公告](https://gxq.cq.gov.cn/hbslgg/202111/t20211130_10056273.html)列明西永大道 25 号和 90 nm 工艺。[批准书第 1、2 页](https://gxq.cq.gov.cn/hbslgg/202112/W020211223655569593359.pdf#page=1)列明租用华润微电子现有 A 栋厂房，建设 12 英寸晶圆生产线，设计年产 36 万片，部分废气处理依托已有 8 吋线的设施。[华润微 2025 年报第 17 页](https://static.cninfo.com.cn/finalpage/2026-04-25/1225190439.PDF#page=17)另述重庆 12 吋业务的产能爬坡进度。
- **重庆安意法**。[高新区环评公告](https://gxq.cq.gov.cn/hbslgg/202402/t20240205_12907988.html)列西永组团 N 分区地块，按两期各 26 万片合计年产 52 万片车规级 MOSFET 芯片。[三安光电 2025 年报第 20 页](https://static.cninfo.com.cn/finalpage/2026-04-25/1225193540.PDF#page=20)给出的 8 吋外延、芯片达产规划是每年 48 万片，当期产能每周 2,000 片，产品进入风险量产。前两项口径是否一致待查，不能用年规划量推算实际产出。
- **武汉新芯**。[厂房及生产线建设工程配套供电项目中标公示](https://ggzyfw.wuhan.gov.cn/whggzy/jygkjt/995115.jhtml)列出高新四路 17 号，拟在现有地块形成每月 5 万片的生产线。[三期场平工程](https://ggzyfw.wuhan.gov.cn/whggzy/jygkjt/984973.jhtml)另有四至描述。两份工程资料在查询环保验收时发现，都只能支持项目线索，不能认定已经验收或投产。分期及与原图产线的关系仍待查。

- **长沙三安**。[芯片生产工艺技术改造项目受理公示](https://www.yuelu.gov.cn/yl_xxgk/xxgkml/xzxk/xzxkgs/202509/t20250912_11996168.html)给出长沙高新开发区长兴路 399 号。技改项目的建设地点能定位厂区，具体产线的投产日期仍需核对。
- **图外项目**。对照生产进度时，从[龙图光罩问询回复第 19 页](https://static.cninfo.com.cn/finalpage/2026-05-28/1225334440.PDF#page=19)读到宁波荣芯 12 英寸线于 2025 年开工、杭州积海规划分阶段建设月产 6 万片的 12 英寸线。[金宏气体较早披露第 190 页](https://static.cninfo.com.cn/finalpage/2023-04-26/1216592872.PDF#page=190)已提到荣芯在宁波和淮安的生产线。宁波两处表述是否对应不同项目或期次仍待查，不重复计厂。淮安按原图单独保留。

### 未覆盖记录与采集器复查

第 9 轮把 48 条缺证据的原图记录交给 MoonFind。[采集器记录](../../public/semiconductors/index.html#fabs/traces?field=采集器)可展开查看选材、测试、失败和修订。[逐轮记录](../../docs/project/cn-semiconductors/fab-research.json)保留程序、样例和版本号。新程序在 236 份旧原件和新增索引中筛选，送审 64 页，提及 26 条记录。另有 14 次接口或下载失败。经逐页归属和独立复核，以下 4 条首次获得字段证据。

- [上海中芯东方](../../public/semiconductors/index.html#fabs/review?row=49)。[中芯国际年报第 32 页](https://static.cninfo.com.cn/finalpage/2022-03-31/1212750692.PDF#page=32)支持 12 英寸代工线、月产 10 万片的规划以及 28 纳米及以上技术方向。实际装机和当期产量另查。
- [北京中芯京城](../../public/semiconductors/index.html#fabs/review?row=2)。[金宏气体问询回复第 17 页](https://static.cninfo.com.cn/finalpage/2023-04-26/1216592872.PDF#page=17)写的是一期建成后的 12 英寸晶圆月产能目标。即使尺寸、规划数量相同，也不能与上海项目合并。
- [西安三星](../../public/semiconductors/index.html#fabs/review?row=16)与[大连 SK 海力士](../../public/semiconductors/index.html#fabs/review?row=12)。[同一材料第 18 页](https://static.cninfo.com.cn/finalpage/2023-04-26/1216592872.PDF#page=18)分别描述 2022 年扩建完成和项目开工。两者都是供应商转述的历史节点，不能说明当前量产情况。另列的第二座 NAND 工厂仅作规划线索。

[成都比亚迪](../../public/semiconductors/index.html#fabs/leads?city=成都)出现在[深桑达问询回复第 28 页](https://static.cninfo.com.cn/finalpage/2024-08-21/1220926006.PDF#page=28)，只有 12 寸晶圆厂房工程名称。沿士兰微回查，[年报第 17 页](https://static.cninfo.com.cn/finalpage/2024-04-09/1219536759.PDF#page=17)把 8 吋与 5、6 吋数据分别归给士兰集昕和士兰集成。[三安光电年报第 37 页](https://static.cninfo.com.cn/finalpage/2026-04-25/1225193540.PDF#page=37)列的是湖南三安两种尺寸的碳化硅配套能力，不能直接换算成器件出货量。图外线索须按厂区、尺寸、分期去重。

第 10 轮继续查剩余 44 条。旧版与三次修订在新的留出样本上都没有净命中，本批未采用采集器。另一路找到[临港新片区一期方案调整公示](https://www.lingang.gov.cn/html/website/lg/index/government/gonggaogongshi/guihuagongshi/1883346289701220354.html)，定位到 XXCY-05 单元 02 街坊。项目规划与企业披露可以对照，现场进展仍缺依据。

第 11 轮复用上次通过的程序，独立复核员按材料作用归纳漏选和误选。修订使本轮净命中由 1 提高到 3，满分 6。64 条候选页记录中有两条指向同一份正文的同一页，实际送审 63 页。对照前 10 轮所有读取记录，47 页首次送审。批量查证仅补到一条原有项目的引文，未新增覆盖行。选材指标变好并不保证事实覆盖增加。

本轮沿企业披露区分了两个北京项目。[燕东微年报第 19 页](https://static.cninfo.com.cn/finalpage/2026-04-29/1225238474.PDF#page=19)分别说明截至 2025 年底，[北电集成](../../public/semiconductors/index.html#fabs/review?row=7)搬入首台设备，燕东科技的 12 英寸线一期已量产。不能把后者的产能归到前者。另见[士兰微半年报第 34 页](https://static.cninfo.com.cn/finalpage/2026-08-25/1225497134.PDF#page=34)中的士兰集华 12 英寸高端模拟项目一期。

累计 254 次检索及复读，186 份不同材料，292 条摘录。原图 32 条有至少一个字段的依据，44 条待补证。第 9 至 11 轮新增的 54 条摘录中有 15 条涉及图外项目、尺寸或分期，不能相加当成 15 家新厂。

### 研究改进与独立补证

第 12 轮起，[研究改进](../../public/semiconductors/index.html#fabs/traces?field=研究改进)展示 MoonFind 自己选择的行动。每轮把五项字段都缺依据的原图行交给它。MoonTown 同时沿供需关系和披露中的项目名追查。两条路径在独立复核后合并。一个字段只有在此前没有证据且同期其他路径没有补齐时，才计入本次改进的独有贡献。补到更具体的进度和新旁证仍可展示。同一页、同一字段的重复摘录、图外候选和差异均不增加覆盖。该方法刻意保守，无法测出以前各轮对后续发现的间接作用。

| 轮次 | MoonFind 的判断和行动 | 实查结果 |
| --- | --- | --- |
| 12 | 默认政务搜索暂停，委托 MoonClaw 编写跨企业全文查询接口 | 初版通过两个样例，但没有选到未读原件。修订版自行处理高亮标签与空白，通过三个样例。9 份入选，8 份取得正文，送审 17 页。 |
| 13 | 全文接口没有补齐字段，转查属地材料、目录与别名 | 8 个查询未带回新原件。存量原文按别名送审 64 页，其中 1 页留下图外线索。 |
| 14 | 用披露人和项目名查未下载的目录件 | 10 份入选，9 份取得正文。送审 64 页，其中 59 页来自存量文件。 |
| 15 | 委托 MoonClaw 开发另一平台的发行人公告接口 | 对 5 个代码分别翻两页，取得两份半年报，送审 64 页。证券代码能定位披露人，仍可能只命中投资动态、地名或封面。 |
| 16 | 根据上轮未产出证据的样本和同期追读结果，缩小到三个地方政府公开查询 | 未取得新的政务原件，按别名找回 7 页存量正文。 |

完整程序、测试和反馈在[逐轮记录](../../docs/project/cn-semiconductors/fab-research.json)中。第 12 轮通过的全文接口版本为 `39519c641a`，第 15 轮的发行人接口为 `134a39d3e8`。二者都通过了真实索引到原件的运行验证。可用入口限定在 MoonFind 已登记的公开查询服务内。第 13 轮采集时还没有存量页标记，表中按原件请求记录核对，第 14 轮起可按页查看来源。

五轮新增 75 次检索与复读、55 份材料和 37 条摘录，其中 20 条涉及图外项目或分期。累计 329 次查证，241 份不同材料，329 条摘录。五次实验共送审 216 页，按批次求和，独立新增原图字段为零。第 15 轮沿中芯国际、裕太微、盛科通信等路径读到第二层企业的材料。检索路径不证明跨层直接供货。

原图获证行从 32 条增至 34 条，仍有 42 条待补证。五项新增字段均来自以下两条同期追读。

- [合肥长鑫一期](../../public/semiconductors/index.html#fabs/review?row=35)。第 13 轮从盛美上海材料中的企业名反查。[合肥城建 2020 年公告第 2 页](https://static.cninfo.com.cn/finalpage/2020-07-14/1208027151.PDF#page=2)说明首座 12 英寸晶圆厂当时已建成，一期设计能力为每月 12 万片。该数字不能当成实际月产量。
- [合肥长鑫二期](../../public/semiconductors/index.html#fabs/review?row=36)。第 15 轮从长鑫科技材料追到长鑫新桥。[太极实业 2021 年公告第 1 页](https://static.cninfo.com.cn/finalpage/2021-08-04/1210649467.PDF#page=1)确认二期 12 英寸项目工程总承包中标，公告时正式合同尚未签署。不能据此确认投产日期。

另有三类信息需要追查。

- [赛微电子的进展公告](https://static.cninfo.com.cn/finalpage/2024-04-10/1219567776.PDF#page=2)说明原合作协议终止，6/8 英寸 MEMS 中试线与研发平台改由海创微元承接。与原图仅列 6 英寸的口径待核，尚缺实际建成证据。
- [上海项目线索](https://static.cninfo.com.cn/finalpage/2026-07-30/1225447099.PDF#page=47)来自供应链企业战略配售核查报告中转述的合作安排，缺项目业主或属地材料。尚无法判断与原图长鑫闳科是否属于同一项目。
- [燕东微工作报告第 2 页](https://static.cninfo.com.cn/finalpage/2026-04-29/1225238600.PDF#page=2)区分燕东科技一阶段量产和二阶段在建。[士兰微项目进展](https://static.cninfo.com.cn/finalpage/2025-04-08/1223027464.PDF#page=1)披露士兰明镓 6 英寸 SiC MOS 芯片当时已具备月产 9,000 片的能力。[立昂微年报第 12 页](https://static.cninfo.com.cn/finalpage/2024-04-23/1219746950.PDF#page=12)将海宁射频线土建完成、设备招标与预计投运分开陈述。三者均有往轮线索，继续按项目和分期归并。

第 16 轮从士兰微沿项目名找到[杭州士兰集昕二期的技改公告](https://static.cninfo.com.cn/finalpage/2020-04-30/1207690274.PDF#page=1)。该项目在已有 8 英寸线上改造，计划新增年产 43.2 万片的能力。后续需对照投产资料，不能加算一座新厂。

### 发布机构与原文复读

2026-12-26，第 17 至 23 轮。[逐厂核实](../../public/semiconductors/index.html#fabs/review)从 42 条待补证出发，新增 59 次检索，保留 58 条原文摘录。按原图行号和字段去重，已有证据从 94 项增至 106 项。首次取得字段证据的有 5 条，另有 37 条仍缺证据。五个字段都有证据的仍是 4 条。新收的 29 条图外摘录含重复项目、分期和别名，不能据此统计新厂数量。

**四条厂址来自一次回读。** MoonTown 给出待核行和以往结果，没有指定网站或接口。第 18 轮 MoonFind 从[中芯国际年报第 7 页](https://static.cninfo.com.cn/finalpage/2026-03-27/1225037057.PDF#page=7)取得官网入口。站内查询和试读起初选中大量导航文字。只读到地址时也无法判断它对应哪条线。第 21 轮重新检查漏读内容，MoonClaw 修订 MoonBit 程序，连同相邻的产线名称重读[代工厂介绍](https://www.smics.com/site/factory_summary)。

|官网产线标识|地址|归属限制|
|---|---|---|
|上海 200 / 300 mm|浦东新区张江路 18 号|两种尺寸同列|
|北京 300 mm 一、二期|北京经济技术开发区文昌大道 18 号|未单独证明中芯北方|
|天津 200 mm|西青经济开发区兴华道 19 号|不外推给西青 12 英寸项目|
|深圳 200 mm|坪山区龙田街道老坑社区高芯路 18 号|未定位深圳 300 mm 线|

在[研究改进](../../public/semiconductors/index.html#fabs/traces?field=研究改进)展开各轮的「发布机构与入口依据」，可区分谁引出了网站和哪份原文支持结论。七批送审累计 51 页。仅第 21 轮的版本 `79b6771d1d` 取得独有增量，四个厂址中三个使原图行首次获得证据。第 22、23 轮虽均通过三个程序样例，实际增量为零。本次实跑验证了公开查询表单和网页回读，尚未通过新发现的 JSON 接口补到字段。

**另外八项来自项目追读和已有文件复查。** 其中武汉长江存储、绍兴芯联集成首次获得原图字段。沿线索检索到文件只能说明发现路径，不能据此断言两个项目有采购关系。

- 沿长鑫科技相关技改项目查到[华海清科问询回复第 19 页](https://static.cninfo.com.cn/finalpage/2026-06-26/1225388764.PDF#page=19)。长存三期、晶合四期、华虹制造无锡项目规划分别新增每月 10 万、5.5 万、8.3 万片。晶合四期还有[公司网站](https://www.nexchip.com.cn/)启动建设的报道标题。这些材料均不能证明实际达产。
- [芯联集成公告](https://static.cninfo.com.cn/finalpage/2024-01-10/1218837532.PDF#page=1)披露 8 英寸硅基线月产能 17 万片，未单列 MEMS。另列 12 英寸每月 1 万片中试线。沿杭绍临空追到[半年报第 29 页](https://static.cninfo.com.cn/finalpage/2026-08-11/1225466534.PDF#page=29)的 12 英寸数模混合线，建设规模每月 5 万片。芯联先进与原图芯联先锋的名称不能互换。
- [龙图光罩问询回复第 19 页](https://static.cninfo.com.cn/finalpage/2026-05-28/1225334440.PDF#page=19)补充了昇维旭和鹏芯微的产线及工艺信息。鹏新旭的公司所在区未计作厂址。天津中芯西青的施工总承包资料只记为工程进展，实际开工和投产时间仍需核实。

## 结论

沿**工作环节**可以列出相当广的分工。沿**企业披露**能还原局部供需网络。沿**具体产品**还不能把每个厂区、每项零部件和每个终端订单串在一起。找到一笔供应关系后，最有用的追加问题是客户还得和谁共同完成这件工作、是否能同时拿到那些配套。

|样本口径|可连接的有向主体对|能同时看到上游及下游的主体|
|---|---:|---:|
|角色索引内，历年交易方表与客户材料|239|34|
|角色索引内，仅交易方表|168|28|
|角色索引内，仅 2025 年末交易方表|22|3|

310 个按业务角色索引的主体中，196 个在至少一端有具名交易或客户证据，包含与角色索引外的交易。共 220 家企业取到 10,241 条交易方披露，194 家有 2025 年末记录。8,056 条为代号或匿名，811 条为待核称谓，1,374 条连线。以上只能描述本批资料的可见性。不能由空缺推断国内缺少某项能力，也不能据此估计行业的覆盖率或国产化率。完整采购内容仍需核对原始文件。

## 天德钰 JD79657 的六个环节

MoonTown 从此前读过的披露中选择了这款电子标签驱动芯片。[单品地图](../../public/semiconductors/index.html#product)的初始记录共 10 轮、29 个问题、114 次检索。21 个问题的首选来源读取失败且没有命中。改查发行人、跨公司全文或旧文件后，这 21 个问题都有材料返回，12 个留下企业或品类证据。其中 8 个引用了当次替代检索命中的文件，另 4 个复用以前引用的原文。16 条关系中，只有工艺和应用两条直接写明型号，均出自同一份招股书。没有独立双方同时指名该型号的交付证据。

| 环节 | 已查到的事实 | 仍缺的证据 |
| --- | --- | --- |
| 材料 | [清越科技督导报告第 5 页](https://static.cninfo.com.cn/finalpage/2023-04-20/1216479417.PDF#page=5)列元太科技供应电子纸膜片。 | 膜片用于模组。未查到该芯片的晶圆材料或贴装材料供应商。 |
| 设备 | [汇成股份招股书第 263 页](https://pdf.dfcfw.com/pdf/H2_AN202208111577128893_1.pdf#page=263)解释江苏汇成光电 2021 年新增测试机台对 8 吋晶圆测试成本的影响。 | 机台品牌、具体工序和是否测试该型号。 |
| 工厂 | [天德钰第 189 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=189)列 2021 年向晶合集成采购晶圆，另向新汇成、江苏汇成光电采购封装测试服务。 | 实际承接 JD79657 的厂区、产线与工艺节点。 |
| 工艺 | [天德钰第 144 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=144)列 JD79657 的分辨率为 200 × 384，采用 COG 封装。 | 哪家工厂完成封装，哪家模组厂实施贴装。 |
| 验证 | [清越科技督导报告第 27 页](https://static.cninfo.com.cn/finalpage/2023-04-20/1216479417.PDF#page=27)记载四色电子纸模组通过性能和可靠性测试，已送样。 | 模组用料表与客户导入结果。尚不能视为 JD79657 通过认证。 |
| 下游应用 | [天德钰第 328 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=328)写明 2020 年开始量产销售，应用于 2.66 至 3.52 英寸智能零售终端。 | 确切采用该料号的屏幕、整机、终端用户。 |

**从经销商反查到模组厂。** 第 2 轮未读到欣泰亚洲的型号目录，MoonFind 转查跨公司披露，找到了[清越科技的回复第 30 至 31 页](https://static.cninfo.com.cn/finalpage/2024-07-06/1220542553.PDF#page=30)。天德钰指定的供货经销商在 2022 年从三诺科技切换到欣泰亚洲。[天德钰第 186 至 187 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=186)也列出两家代理商。第 3 轮沿清越科技追问膜片和贴装设备。两家披露补出了渠道关系，仍缺芯片型号。

**同一家公司可以扮演不同角色。** [天德钰第 185 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=185)列向元太科技直销电子标签驱动芯片，2020 年 427.38 万元、2021 年 800.53 万元。[清越科技第 32 页](https://static.cninfo.com.cn/finalpage/2024-07-06/1220542553.PDF#page=32)又列元太科技供应膜片。这两笔业务不能拼成同批物料的去向。无锡威峰的 513.37 万元属于[跨页直销表的 2019 年](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=186)，早于 JD79657 量产销售。

**单独人工复查。** [Orient Display 产品目录](https://orientdisplay.com/resources/downloads/display-list/)将 SSD1685/JD79657 并列在 2.90 英寸、168 × 384 红色电子纸屏的一行。第 10 轮时系统尚未发现此站。后续自主找到同站目录地址，仍未取得正文。它提供了查找模组数据表的方向，尚不证明实际装配或出货。屏幕分辨率和驱动规格应分开核对。

## JD79657 单品第 11 至 20 轮

[跨站查证](../../public/semiconductors/index.html#product/lookup)记录中，第 11 轮精确搜索完整料号，同时找到了 Orient Display 目录与 GLYN 托管的模组图纸。前者返回 HTTP 403。第 17 轮在线搜索不可用，改用英文制造和厂址词重排旧结果后取得 SEEKINK 官网。10 轮新增 29 个问题，88 次检索。跨站尝试涉及 14 个不同地址，6 个正文匹配，实际引用其中 2 个。第 20 轮累计 41 条关系，3 条直接写明芯片型号。

| 沿原件确认的五项事实 | 能确认到哪一步 |
| --- | --- |
| [E027A10 A1 第 6 页](https://www.glyn.com/Daten/DSS/Holitech/Products/Specifications/E027A10-A1.pdf#page=6)的 2.7 英寸电子纸模组图纸标明驱动 IC 为 JD79657。 | 模组有 300 gate × 200 source。芯片规格 200 × 384 另见[天德钰第 144 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=144)。图纸不能证明采购、出货或终端客户。 |
| [第 16 页](https://www.glyn.com/Daten/DSS/Holitech/Products/Specifications/E027A10-A1.pdf#page=16)列出静电放电条件，接触 ±2 kV、空气 ±6 kV。 | 同页还有高低温运行条件。第 20 轮追读到运输包装跌落顺序、储存和非工作测试的白屏要求。缺实际样品的测试结果。 |
| [第 12 页注 11-2](https://www.glyn.com/Daten/DSS/Holitech/Products/Specifications/E027A10-A1.pdf#page=12)写明亮度测量仪器 Eye - One Pro Spectrophotometer。 | 第 13 页列反射率计算方法。仪器用于模组光学测量，不能据此推定晶圆制造或封测设备。 |
| [SEEKINK 官网](https://www.seekink.com/about-us/)列江西、越南产线。[合力泰半年报第 11 页](https://static.cninfo.com.cn/finalpage/2025-08-16/1224500016.PDF#page=11)也称越南是兴泰科技的生产基地。 | 页眉识别提示 Jiangxi Xingtai Technology Inc.，人工看[扉页](https://www.glyn.com/Daten/DSS/Holitech/Products/Specifications/E027A10-A1.pdf#page=1)复核为江西兴泰科技股份有限公司。人工复核官网原页可定位到江西吉安。未查到 E027A10 的厂区分配。 |
| [天德钰第 188 至 190 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=188)分别披露 BUMP、CP、DieSaw 工段单价和封装测试采购。 | 工段价格与供应商汇总不能逐项匹配。JD79657 只确认 COG，晶圆来源、凸块、测试、切割和贴装的实际承接方待查。 |

## JD79657 单品第 21 至 25 轮

[自编采集器与试跑记录](../../public/semiconductors/index.html#product/lookup)可展开查看程序。研究员从上一批英文官网入口识别到中文站，沿栏目和文章中的真实链接取回正文。第 21 轮先写厂址采集器，再修订到 6 个测试。第 22 轮换了企业英文名，仍按入口文档复用该版本。两次修订虽通过样例，却没有提取到子页，均未采用。第 23 轮把此前漏过的车间报道纳入提取。第 24 轮从设备推进到模组封装工艺。第 25 轮追查邦定设备，未将定位机械臂或 AOI 归为邦定设备。人工作了执行器改进，包括识别图片下的报道标题、过滤重复段落和重看已读链接。具体网站选择、程序、测试和修订来自 MoonTown 会话。详细机制见 [MoonFind](../../../moonfind/docs/DISCLOSURES.md)。

| 新证据 | 适用范围与缺口 |
| --- | --- |
| [中文官网](https://www.seekink.cn/abouts.aspx?cid=19)列企业位于吉州区工业园区，[英文官网](https://www.seekink.com/about-us/)列吉安和越南两处制造基地。 | 第 21 轮将吉州区推及电子纸基地，复核后只将区县作为企业所在地。[联系页](https://www.seekink.com/contact-us/)的门牌标为总部，不能用来确认生产车间。两站来自同一企业。 |
| [兴泰转载《经济日报》](https://www.seekink.cn/news-detail.aspx?id=16222&cid=23)描述机械臂在模组封装线上定位，误差在 0.1 毫米以内，单线每小时稳定产出 900 余片。 | [人工复核的同篇报道](https://gr.cri.cn/20261020/ef8f3339-99f3-4dcb-a2bd-31b943c7b297.html)刊于 2026 年 10 月 20 日。转载不增加独立证据。指标只有报道口径，不能外推全年产能。 |
| [另一篇车间报道](https://www.seekink.cn/news-detail.aspx?id=16224&cid=23)提及无尘车间用 AOI 视觉检测设备筛查瑕疵。 | 设备品牌、机型与产线编号待查。该文提到的产线自动化率接近 80%，前文的整体自动化率为 73%，口径未统一。 |
| 模组的制程数据通过 MES 逐片记录。[同一篇原文](https://www.seekink.cn/news-detail.aspx?id=16222&cid=23)还描述与供应商共同验证防水胶和改进边缘封装结构。 | 电子纸模组防潮封装不能说明驱动芯片的邦定工序。没有证据将上述线体、设备或配方对应到 E027A10。 |
| [汇成股份招股书第 157 页](https://pdf.dfcfw.com/pdf/H2_AN202208111577128893_1.pdf#page=157)列出测试机、探针台、晶圆切割机等自用设备。[2023 年报第 70 页](https://static.cninfo.com.cn/finalpage/2024-04-20/1219705975.PDF#page=70)列江苏汇成的年产 12 万片 12 吋晶圆凸块封测生产线技改项目。 | 设备表截至 2021 年末，项目列示环评批复。无法推定设备归属该线、已达产或加工过 JD79657。 |

## JD79657 单品第 26 至 27 轮

[单品网络](../../public/semiconductors/index.html#product)累计 75 个问题、260 次检索、53 条关系，其中 3 条直接指明型号。两轮新增 4 个问题，15 次检索引用 6 份原件。新增引用只有一份。没有新增型号级关系。

[MoonFind 独立运行记录](../../docs/project/cn-semiconductors/collector-runs.json)中，首版程序通过 6 例，第二次查询发现子页只覆盖三个提问词中的两个。MoonClaw 修订后通过 10 例，沿英文站、中文站、新闻中心、铜牌报道、半年度总结取回工艺资料。禁用会话入口再查其他问题仍然可用。第 26 轮 MoonTown 直接复用该程序。[查证页](../../public/semiconductors/index.html#product/lookup)可查看本轮提问词、试读和实际引用。

| 原文 | 可以确认的内容 | 仍需核实 |
| --- | --- | --- |
| [兴泰英文官网](https://www.seekink.com/about-us/)与[半年度总结](https://www.seekink.cn/news-detail.aspx?id=16211&cid=23) | 英文官网将江西吉安和越南列为配备自动产线的生产基地。总结列出适用于大、中、小尺寸和柔性产品的产线，以及 UV、全层压工艺。 | 两处披露均来自兴泰，工艺清单是公司口径，未分配到具体厂区。总结原页后续直连返回 403，本次来自带摘要的既有网页捕获。可核对[第 26 轮原文摘录](../../docs/project/cn-semiconductors/research.json)。 |
| [汇成股份 2023 年报第 70 页](https://static.cninfo.com.cn/finalpage/2024-04-20/1219705975.PDF#page=70) | 江苏汇成年产 12 万片 12 吋晶圆凸块封测产线技改对应扬环审批（2023）05-33号。 | 须查环评原件的设备表。汇成股份在别处披露的探针台不能移到该产线。 |
| [天德钰招股书第 188 至 189 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=188) | 2021 年向联芯集成电路制造（厦门）有限公司采购晶圆。 | 采购方披露未将该项对应到 JD79657。BUMP 采购价格也不能确定凸块金属或承担工序的厂商。 |

[E027A10 图纸第 6 页](https://www.glyn.com/Daten/DSS/Holitech/Products/Specifications/E027A10-A1.pdf#page=6)仍能确认设计指定 JD79657。具体晶圆厂、模组生产线、贴装机型号和实际批次均待查。下一步优先找能把工序落到厂区的设备表或装机记录。

## JD79657 单品第 28 至 31 轮

[单品追查](../../public/semiconductors/index.html#product/lookup) · [逐轮记录](../../docs/project/cn-semiconductors/research.json) · [MoonFind 独立试跑](../../docs/project/cn-semiconductors/inspection-runs.json)

累计 84 个问题、297 次检索和 62 条关系，3 条直接涉及型号。第 28 至 31 轮新增 9 个问题、37 次检索，涉及 7 份不同原件摘要，未新增型号级关系。第 28 轮沿用之前的研究流程。

第 29 轮三次开发均未通过测试。第 30 轮修订版通过 9 例，另一个通过 12 例的版本在相同留出样本上没有改善，继续用前版。第 31 轮对照旧版，自行开发并选用 `8ce64329`，通过 18 例，抽取净命中由 3/6 变为 4/6，人工隐藏正例后的复测为 4/6。复核员按问题挑选正反例，净命中为命中正例数减误选反例数。不同问题的分数无法直接对比。

单独禁用编程与复核服务再换问题，复用 `8ce64329` 重跑测试，在已有本地材料上用时约 2.71 秒，漏选自检补回 1 条。另一次复核把阅读窗口从前后各两行扩展为六行，在 2023 年 11 月可行性报告第 6 页取得了 CP、COG 和 COF 的完整说明。OCR 仍有文号错读，扫描样例来自年报原页的无文字层转制件，不能据此判断自然扫描件的整体识别效果。

**能够定位江苏汇成的扩能项目，仍不能定位 JD79657 的生产批次。** 天德钰披露向江苏汇成采购封装测试，未指定这个型号。江苏汇成在同一张表中出现多个建设项目。按[汇成股份 2023 年报第 70 页](https://static.cninfo.com.cn/finalpage/2024-04-20/1219705975.PDF#page=70)逐行核对后，分开追问。

**扬环审批（2023）05-33号** 对应年产 12 万片的 12 吋晶圆凸块封测生产线技改。[2023 年 5 月地方报道](https://www.jsstb.gov.cn/yangzhou/202305/t20230519_12535762.htm)提到当年 3 月通过市级开工认定，引进 DN4 测试机等设备，晶圆测试和玻璃覆晶封装的年产能力分别为 12 万片、1.8 亿颗。报道入口由人工补充，正文由 MoonFind 采集。项目名称、企业及规模相合，报道没有列批复号。保留原文 DN4 的拼写，不能改作另一项目的 ND4 或 P-N4。开工认定不证明设备到厂或达产。

**扬环审批（2023）05-51号** 对应另一项 12 吋先进制程新型显示驱动芯片晶圆测试与覆晶封装扩能工程。第 30 轮从接口选出的[可行性报告第 6 页](https://static.cninfo.com.cn/finalpage/2023-11-03/1218243037.PDF#page=6)与[第 9 页](https://static.cninfo.com.cn/finalpage/2023-11-03/1218243037.PDF#page=9)核对到江苏汇成光电有限公司使用江苏省扬州市高新区金荣路 19 号现有厂房。文件第 6 页还载有合肥另一个项目的结尾，地址切勿混用。[审核问询回复第 22 至 23 页](https://static.cninfo.com.cn/finalpage/2024-05-14/1220042246.PDF#page=22)披露 2023 年 10 月 20 日取得该批复。没有取得生态环境部门签发的完整批复附件。

### 05-51 的车间和设备预算

MoonFind 首次补查下载了审核问询回复，返回的摘录没有覆盖完整设备表。人工在原件中定位后，另向 MoonFind 提出按车间查设备的问题，未提供页码、具体型号或数量。[第五次独立运行](../../docs/project/cn-semiconductors/inspection-runs.json)复核了 85 个窗口和索引项，把前后文调到各六行，取回 [9 月问询回复第 40 页](https://static.cninfo.com.cn/finalpage/2023-09-23/1217927167.PDF#page=40)和 11 月回复第 43 页，能读到 P-N4、PROBER-N4、P-IK、P-UF 和 Descum。未读全玻璃覆晶和薄膜覆晶设备行。独立运行记录只附有“晶圆测试设备”字样的原始窗口，重复窗口不能累加数量。

下表为人工对照[2023 年 11 月回复第 42 至 44 页](https://static.cninfo.com.cn/finalpage/2023-11-04/1218246824.PDF#page=42)和[2024 年更新版同页](https://static.cninfo.com.cn/finalpage/2024-05-14/1220042246.PDF#page=42)的结果。两个版本同源，不能当成两个独立证人。

| 工序 | 洁净装修工程量 | 预算设备数 | [设备表](https://static.cninfo.com.cn/finalpage/2024-05-14/1220042246.PDF#page=43)中的例子 |
| --- | ---: | ---: | --- |
| CP 晶圆测试 | 1,000 ㎡ | 150 台 | P-N4 测试机 38 台、PROBER-N4 70 台、P-UF 40 台 |
| COG 玻璃覆晶封装 | 929 ㎡ | 94 台 | G-DS 切割机 22 台、G-LS 雷射切割机 5 台、G-PP 晶粒挑拣机 17 台 |
| COF 薄膜覆晶封装 | 764 ㎡ | 24 台 | F-N3 测试机 3 台、F-IB 内引脚接合机 6 台、F-PT 点胶机 9 台 |

设备表 24 行的数量加总与[第 44 页合计](https://static.cninfo.com.cn/finalpage/2024-05-14/1220042246.PDF#page=44)一致，共 268 台。装修改造工程量另有仓库 960 ㎡。设备预算不能证明实际采购、装机、设备编号、生产批次或工序顺序。[竣工环保验收公示](https://zhuohuan-ep.com/mes/18_908)只找到检索线索，监测报告表未读到，继续追实际建设与环评对照表。

## JD79657 存量复查

第 32 轮后，MoonTown 只向 MoonFind 传入型号。两次隔离复跑没有人工入口、关键词、页码、预期结果、之前的计划或程序。[第一次](../../docs/project/cn-semiconductors/archive-run.json)有 329 份资料，其中 15 份为原 PDF。[第二次](../../docs/project/cn-semiconductors/archive-replication.json)有 333 份资料，其中 19 份为原 PDF。都从既有披露库出发，未测试从空白网络重建资料库。系统从[天德钰招股书](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=189)找到企业间的封测采购关系。由此选出的扩能项目只是协作方调查对象。

**遗漏了多少。** [正式复查](../../public/semiconductors/index.html#product/inventory)在原件中找到 10 张带有序号、数量、单价和金额的表。按逐行内容合并相同版本后有两张、38 行，历史摘录完整保留其中 13 行。目标项目五版共 24 行，历史摘录跨版命中 11 行，尚差 13 行。单看最新版本，有摘要及网址匹配的三次历史取证，保留了表头，没有完整明细。用本次正式复查的检索词重跑旧方法能取到 10 行。这里只计算可识别明细，未按页数推断全文利用率。

**能否自行读全。** 三个独立编译的 MoonBit 程序均从[设备预算原表](https://static.cninfo.com.cn/finalpage/2024-05-14/1220042246.PDF#page=43)选回[相同的 24 行](../../docs/project/cn-semiconductors/equipment-budget.csv)。CP 5 行 150 台、COG 14 行 94 台、COF 5 行 24 台，与次页总计 268 台相符。同一发行人的其他四个版本复测均一致。另一项目的 14 行不计入本项目。

**实际建设。** [募集说明书](https://static.cninfo.com.cn/finalpage/2024-08-05/1220791445.PDF#page=217)将实施主体和地址对应到江苏汇成光电有限公司、扬州高新区金荣路 19 号。该项目工程进度从 [2023 年末的 25%](https://static.cninfo.com.cn/finalpage/2024-04-20/1219705975.PDF#page=39)升到 [2024 年末的 73.73%](https://static.cninfo.com.cn/finalpage/2025-03-28/1222924742.PDF#page=38)，[2026 年半年报第 29 页](https://static.cninfo.com.cn/finalpage/2026-08-13/1225469610.PDF#page=29)列 100%。复核同表，半年内转入固定资产 777.37 万元。[结项公告](https://static.cninfo.com.cn/finalpage/2026-06-30/1225396961.PDF#page=1)涉及两项扩能与补流，[专项报告](https://static.cninfo.com.cn/finalpage/2026-08-13/1225469608.PDF#page=7)列本项目达到预定可使用状态的时间为 2026 年 6 月。[半年报第 154 页](https://static.cninfo.com.cn/finalpage/2026-08-13/1225469610.PDF#page=154)另列在安装设备余额，没有逐项归属。不能由此计算机台安装完成率。

**工序。** 回查[汇成股份招股书第 114 至 116 页](https://static.cninfo.com.cn/finalpage/2022-08-12/1214276795.PDF#page=114)，公司 CP 工序用测试设备和探针台逐粒电测，标记不合格晶粒。COG 经过覆膜、背磨、去膜切割、UV 清洗、挑拣入盘及目检，后续玻璃接合由面板或模组厂完成。COF 则把金凸块接合到卷带内引脚，填胶烘烤、刻号、检测和整卷包装。这是公司工艺说明。跨站检索仍受限，尚无可逐行核对的项目实际建设对照表、设备验收记录或 JD79657 的批次流转记录。

## JD79657 项目环评与实装核对

[天德钰招股书第 144 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=144)将 JD79657 的封装方式列为 COG。第 33 轮复查仍未找到这个型号的贴装方或厂内批次。封装方式相符只能缩小查证范围。

**第 33 轮后，能核对两个版本的计划，仍缺现场凭证。** 江苏汇成光电有限公司在扬州高新区金荣路 19 号实施 12 吋晶圆测试与覆晶封装扩能项目，代码 2306-321003-07-02-182816。[环评公示附件](https://www.hj.gov.cn/zfxxgk/zjdzfxxgk/yzgxqchjd/fdzdgknr/tzgg/art/2023/art_f78bf36fed894adeaa0c1a173e0fdc54.html)将三组工艺放在 [2 号生产厂房的现有或闲置区域](https://www.hj.gov.cn/cms_files/filemanager/837460888/attach/20249/29456bba1f5a404ab125d78135fc44c7.pdf#page=27)。这里按三组工序对照，不能据此认定有三栋独立厂房。

[环评表 2-2](https://www.hj.gov.cn/cms_files/filemanager/837460888/attach/20249/29456bba1f5a404ab125d78135fc44c7.pdf#page=19)预计全厂封测设备从 470 增至 738 台／套。对照 [2024 年设备预算](https://static.cninfo.com.cn/finalpage/2024-05-14/1220042246.PDF#page=43)，两者都增加 268 台／套。对照只使用环评的变化量。下表中的数量顺序为预算、环评。

| 工序组 | 预算项 / 环评项 | 两份计划各自增量 | 逐项核对 |
| --- | ---: | ---: | --- |
| CP 晶圆测试 | 5 / 3 | 150 | P-N4 一致。P-IK 为 1、2，P-UF 为 40、110。环评未单列 PROBER-N4 70 台和 Descum 1 台。 |
| COG 玻璃覆晶 | 14 / 12 | 94 | 9 项一致。G-AI 为 1、4，G-DS 为 22、27。G-CW 各 1 台，预算写涂布机，环评写研磨机。环评未单列 TrayAOI 3 台和 G-LS 5 台。 |
| COF 薄膜覆晶 | 5 / 5 | 24 | F-N3、F-IB、F-MK、F-OV、F-PT 的名称、型号和数量均一致。 |

[24 项设备对照](../../docs/project/cn-semiconductors/equipment-comparison.csv)中，15 项一致、4 项数量不同、1 项同型号异名、4 项未匹配。差额相同不能证明替代采购或设备合并。[15 道设计工序](../../docs/project/cn-semiconductors/design-process.csv)据[环评第 27 至 30 页](https://www.hj.gov.cn/cms_files/filemanager/837460888/attach/20249/29456bba1f5a404ab125d78135fc44c7.pdf#page=27)整理。晶圆测试筛选、标记与外检，玻璃覆晶段检验、研磨、切割、选晶及外检，随后部分产品进入薄膜覆晶段，经进料检验、内引脚接合、填胶、烘烤、刻印、测试及外检。现场工序和设备编号仍未核实。

**验收公示与原件。** MoonFind 在两个检索接口暂停时经搜狗自行找到了[江苏卓环的公示地址](https://zhuohuan-ep.com/mes/18_908)。原站未返回可读正文，存档接口也未返回可核实副本。另行检索的索引摘要有“汇成光电验收（公示稿）”字样，发布日期与公示期起始年份冲突，未用作验收日期。[扬环审批〔2023〕05-51 号](https://hj.yangzhou.gov.cn/zfxxgk/bmzfxxgk/sthjj/fdzdgknr/ywgz/pfgg/art/2023/art_8ed51bef22c14f41bc2c7d41f237475e.html)要求组织验收。[募集资金项目结项公告](https://static.cninfo.com.cn/finalpage/2026-06-30/1225396961.PDF#page=1)支持项目进展。这两份材料均不能代替分期验收的实际建设对照表和监测工况。还需要完整料号和生产批次才能证明 JD79657 经由这些设备。

## 第 15 至 26 轮，跨来源核对四层

[同一事实互证](../../public/semiconductors/index.html#research/confirmed) · [按资料查](../../public/semiconductors/index.html#research/sources) · [复查目录](../../docs/project/cn-semiconductors/origins.json)

48 个新问题中，两项能从不同主体确认同一事实。一个把晶圆厂和设计方连到一份合同，另一个厘清第一工厂的法人。两项都来自原始披露。其余有 6 项互补、37 项单方、2 项未找到、1 项读取不全。以下逐项说明原文能支持到哪一步。

- **产品**　[晶合集成第 406 页](https://static.cninfo.com.cn/finalpage/2023-04-26/1216593341.PDF#page=406)与[天德钰第 428 页](https://static.cninfo.com.cn/finalpage/2022-09-22/1214641592.PDF#page=428)共同指向 2021 年 5 月 12 日的产能预约。晶合列出 150、110、90、55 纳米晶圆代工。结合[工艺平台](https://www.nexchip.com.cn/zh-cn/Service/Platform)仍无法确定哪款芯片在哪个节点交付。
- **工厂**　[靖江拟批公示](https://www.jingjiang.gov.cn/xxgk/zdlyxxgk/sthj/xmspgs/art/2025/art_9a3846a812a449fe8090e8add1d525a1.html)与[批复公告](https://www.jingjiang.gov.cn/xxgk/zdlyxxgk/sthj/xmspgs/art/2025/art_95247ac4ee154789b431c67c27cdedd5.html)把先锋精科加热器精密半导体零部件项目定位到新港大道 195 号鼎电科技厂区。清洗、铝件退膜及洁净车间属于计划建设内容。晶合[厂务升级监理招标](https://ggzy.hefei.gov.cn/jyxx/002001/002001001/20241230/beb7caa9-d47e-4040-993e-23806f8f2972.html)与[二次招标](https://ggzy.hefei.gov.cn/jyxx/002001/002001001/20250122/d4cf4e61-0813-4520-9388-081affc77b15.html)都指向合肥西淝河路 88 号，备案号有别。两份公告不能用来认定具体气体供方。
- **协作**　[颀中科技公告第 8 页](https://static.cninfo.com.cn/finalpage/2023-06-03/1216978953.PDF#page=8)和[西安奕材招股书第 77 页](https://static.cninfo.com.cn/finalpage/2025-10-22/1224723727.PDF#page=77)均列西安奕斯伟硅片技术有限公司，成立于 2018 年 2 月 9 日。后者还说明该全资子公司承担第一工厂的采购和生产。[官网认证进展](https://www.eswinsi.com/news/info/40.html)未给出可核对的具体客户。不能据此建立供货关系。
- **技术演化**　MoonTown 在[报道](https://finance.sina.com.cn/stock/aigc/zl/2026-11-25/doc-inizxaut4404014.shtml)找到思特威的专利号。另经人工补查[申请公开文本 CN117374089A](https://patentimages.storage.googleapis.com/36/3e/cd/efdff658094f48/CN117374089A.pdf)，像素结构申请日为 2022 年 6 月 30 日，公开日为 2024 年 1 月 9 日。报道将申请公布日期列为 2026 年 11 月 24 日，与原文首页不符。本次自动回查公开号遇到 HTTP 503，目录保留了另查的原文地址。另有[晶合 28 纳米栅氧退火与可靠性研究](https://doi.org/10.1109/isset70600.2026.11682173)的题名和作者单位。申请公开与论文均不能证明工厂量产或产品采用。

235 次检索中有 86 次扩展检索，33 次取得材料（其中 31 次有材料通过后续筛选），3 次空回，50 次读取有问题且无材料。13 个问题引用过扩展资料。检索中出现的 47 个网址包括复用的早期试读结果。排除 6 篇单位不符的论文和 1 个招聘页面，补回专利原文后，目录有环评相关 5、招投标 2、产品目录 17、客户认证相关 4、专利 7、论文元数据 6。遇到搜索入口暂停或网站不可读时，仍应保留缺口。

## 前 14 轮沿新线索走了多远

[查看追查过程](../../public/semiconductors/index.html#research/leads) · [跨主体对照](../../public/semiconductors/index.html#research/cross)

14 轮、56 个问题，覆盖 31 对主体。179 次检索中 17 次出现读取失败，正文命中 97 个 PDF 链接。被引用的 28 份不同正文来自 14 个披露主体。12 个新组合全部有后续调查，其中 8 个名称原先未收录。9 项互补、39 项单方、7 项未找到、1 项读取不全。系统没有将任何一项标为同一事实互证。

最清楚的一条延伸来自图像传感器。第 7 轮查华天和思特威，第 10 轮转向同页的晶方。沿同一客户又能追到晶圆工艺平台和厂务供应。[新增路径](../../public/semiconductors/index.html#paths)的五条摘录另行回查了原文，未改动上表的底图统计。

- **产品**　[思特威招股书第 235 页](https://static.cninfo.com.cn/finalpage/2022-05-17/1213369665.PDF#page=235)列出 2021 年 1 至 9 月向晶方科技、华天科技采购封装测试分别为 13,047.78 万元、8,648.25 万元。华天在此合并两家公司，不能直接分到某厂。
- **协作**　[晶合集成招股书第 227 页](https://static.cninfo.com.cn/finalpage/2023-04-26/1216593341.PDF#page=227)记载 2020 年的 90BSI 合作协议。[思特威 2022 年报第 17 页](https://static.cninfo.com.cn/finalpage/2023-04-29/1216711693.PDF#page=17)另述共同推出背照式工艺平台。无法把上述封测采购落实到同一款芯片。
- **工厂**　[晶合供气合同](https://static.cninfo.com.cn/finalpage/2023-04-26/1216593341.PDF#page=409)列出两家供方和气体种类，仍缺各自供气量与方式。另一个分支从[西安奕材招股书第 4 页](https://static.cninfo.com.cn/finalpage/2025-10-22/1224723727.PDF#page=4)能区分一厂达产与二厂建设。
- **技术演化**　晶合的背照式 CIS 研发项目从[2024 年报的延期](https://static.cninfo.com.cn/finalpage/2025-04-21/1223174863.PDF#page=112)到[2025 年报记载的 2026 年 2 月获准结项](https://static.cninfo.com.cn/finalpage/2026-03-27/1225037053.PDF#page=97)。还需产品出货或客户材料确认量产。

## 三条同年度关系

- **燧原科技**。2025 年[采购明细](https://static.sse.com.cn/stock/disclosure/announcement/c/202606/002175_20260608_VHEH.pdf#page=177)列深南电路 9,597.28 万元和天通精电 6,523.09 万元，均为板卡加工。同期[对腾讯科技（深圳）销售](https://static.sse.com.cn/stock/disclosure/announcement/c/202606/002175_20260618_55YX.pdf#page=174)的 AI 加速卡及模组为 76,811.89 万元。前三家直接材料商仍以 A、B、D 标示。板卡加工企业、材料商、芯片代工商应分开。该年度的汇总数据无法把腾讯的具体批次分配给任何一家加工商。
- **芯联集成**。[立昂微](https://static.cninfo.com.cn/finalpage/2026-04-28/1225214695.PDF#page=31)对其销售 21,002.97 万元，[晶丰明源](https://static.cninfo.com.cn/finalpage/2026-04-18/1225121857.PDF#page=33)向其采购 9,943.89 万元。两端有不同企业的年报。所用晶圆、产品与批次的对应关系仍未知。另有[为蔚来生产自研模块的协议](https://cn.unt-c.com/html/news/95.html)，它本身不证明以上采购用于该项目。
- **臻宝科技**。[主要交易方表](https://basic.10jqka.com.cn/688797/operate.html)同时出现菲利华和京东方。石英和精密部件也服务显示面板等行业。继续查清洗、翻新、首次供件如何分开列支，避免把整个公司归为晶圆厂供应。

## MoonTown 复查后改变了什么

**相同客户、不同配套。** [先锋精科问询回复](https://static.sse.com.cn/stock/disclosure/announcement/c/202312/001836_20231227_MLYC.pdf#page=48)区分中微的腔体与内衬、拓荆的匀气盘、华海清科的托盘轴。[另一份回复](https://static.sse.com.cn/stock/disclosure/announcement/c/202312/001836_20231227_W60S.pdf#page=185)列出多类在手订单。2025 年，[先锋](https://static.cninfo.com.cn/finalpage/2026-04-10/1225089537.PDF#page=42)对拓荆销售占自身销售的 6.63%，[恒运昌](https://static.cninfo.com.cn/finalpage/2026-04-28/1225214508.PDF#page=43)为 57.37%。两个分母属于各自企业，不能当作拓荆的采购份额。替换一个部件还取决于设备商的装机验证和晶圆厂的导入。

**一个设计方并行采购。** [晶合集成客户产品表](https://static.sse.com.cn/stock/disclosure/announcement/c/202112/000872_20211231_HBC5.pdf#page=19)和[颀中科技封测客户表](https://www.sse.com.cn/disclosure/listedinfo/announcement/c/new/2025-08-05/688352_20250805_B64I.pdf#page=137)都涉及集创北方和联咏。[集创北方](https://static.sse.com.cn/stock/disclosure/announcement/c/202206/001213_20220630_FXOM.pdf#page=16)列京东方为主要客户。可以确认显示驱动相关工作有交集。两家工厂的直接交易、同款产品流转和具体面板型号仍待证实。[晶合的设备明细](https://static.sse.com.cn/stock/disclosure/announcement/c/202112/000872_20211231_HBC5.pdf#page=31)还显示同一生产体系需要不同来源的沉积、刻蚀和光刻设备。

## 下一步在哪找环境信息

1. 先针对晶合显示链和燧原板卡链，分别补同一时间、同一厂区或同一产品系列的双向材料。优先找原厂认证、客户问询回复、采购品类和扩产材料。对平台或代号继续保留缺口。
2. 在[亦庄验证平台](https://kfqgw.beijing.gov.cn/ywdt/kjcgzhgd/kjqy/202609/t20260918_4870236.html)和[无锡封装中试平台](https://www.wnd.gov.cn/doc/2025/05/16/4564369.shtml)查哪几家愿意一起试、谁提供样件和试线、试完之后谁愿意在量产中采用。通过验证、进入目录、取得订单是三件事。
3. 补工厂实际依赖的电力与超纯水、特气配送、厂务总包、备件清洗、失效分析、保税物流及人才来源。优先从项目环评、厂区招标、园区公用设施和运营单位向外扩。这些条件目前主要停留在角色层。
