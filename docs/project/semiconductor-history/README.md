# 用半导体发展史测试 MoonProp

2026 年 12 月 29 日 · [按发生年回放](../../../.tmp/semiconductor-history/public/index.html#clock=year) · [样本与来源](batch.json) · [复现脚本](replay.mbtx)

**复测**　初测暴露的三个反例已修复。下文保留修复前截图和结果。[修复后的 2023 年末](fixed-2023.png)只显示截至当时的五条披露。2020、2022、2023 和 2024 年末筛选这座工厂的待跟进计划，各剩当时有效的一项。2025 年 1 月 16 日归零。按记录日回到入账前一天，列表和分布都为空。

归档命令现在会拒绝使用准备阶段原文证明大规模交货的标题。`replay.mbtx` 同时断言缺引文和错误交付声明必须被拒绝。该规则仅针对部分阶段用语，不能自动核实归属及所有叙述。另见 [MoonTown 独立取样试验](https://github.com/vectie/moontown/tree/main/docs/project/industry-history)，该试验不读取这份事后选编的年表。


## 这轮测了什么

人工按公开原文和机构回顾整理了 1947 至 2025 年间的 40 条记录，引用 32 个网页或文件，涉及 10 个主题、29 个发生年份。样本按测试需要选取，不能用各年条目数衡量产业热度。本次用真实的归档命令与当前网页测试记录、检索和回放。没有运行 MoonTown 自主发现或 MoonFind 采集，不评估检索召回率。

| 样本范围 | 问题 | 判断依据 |
| --- | --- | --- |
| 晶体管到集成电路 | 能分开实验、论文与专利的时间吗 | [贝尔实验室回顾](https://www.nokia.com/blog/the-transistor-75-years-since-the-famed-nokia-bell-labs-invention-changed-the-world/)、[1948 年论文](https://journals.aps.org/pr/abstract/10.1103/PhysRev.74.230)、[诺伊斯专利](https://patents.google.com/patent/US2981877A/en) |
| 集成度与计算芯片 | 预测的提出、修订和商业产品会混淆吗 | [摩尔 1965 年原文](https://download.intel.com/newsroom/2023/manufacturing/moores-law-electronics.pdf)、[1975 年修订的回顾](https://www.intel.com/content/www/us/en/newsroom/news/gordon-moore-obituary.html)、[4004 的开发经过](https://www.intel.com/content/www/us/en/newsroom/opinion/chip-that-changed-world.html) |
| 制造分工和厂区 | 企业成立、工程开工与产线投产是否混淆 | [台积电代工模式](https://www.tsmc.com/english/aboutTSMC/dc_infographics_foundry)、[中芯北京自行监测方案第 1 页](https://www.smics.com/uploads/61f5e798/bjjcfa.pdf#page=1) |
| EUV 光刻 | 能否分清合作研发、原型机交付和量产 | [ASML 的回顾](https://www.asml.com/en/company/stories/2022/making-euv-lab-to-fab)、[N7+ 公告](https://pr.tsmc.com/english/news/2010)、[High NA 联合实验室](https://investor.asml.com/news-releases/news-release-details/asml-and-imec-open-joint-high-na-euv-lithography-lab-offering-early-development-platform-leading-edge-semiconductor-ecosystem) |
| NAND、封装与高带宽存储 | 能否区分不同型号与生产阶段 | [三星 V-NAND](https://news.samsung.com/global/samsung-starts-mass-producing-industrys-first-3d-vertical-nand-flash)、[台积电与博通](https://pr.tsmc.com/english/news/2026)、[SK 海力士 HBM4](https://news.skhynix.com/en/sk-hynix-completes-worlds-first-hbm4-development-and-readies-mass-production/) |

## 初测的三个失败样例（修复前）

### 1. 一句真实引文可以搭配错误结论

[SK 海力士 2025 年 9 月公告](https://news.skhynix.com/en/sk-hynix-completes-worlds-first-hbm4-development-and-readies-mass-production/)支持完成 HBM4 开发和量产准备。将同一条证据分别放入临时账本，得到下面的结果。

| 操作 | 归档器实际结果 |
| --- | --- |
| 使用正确判断与原文 | 接受 |
| 保留正确判断，将引用片段换成不存在的文字 | 拒绝 |
| 保留真实原文与引用片段，故意把标题改为已大规模交货 | 追加和校验均通过 |

现有检查能确认引用片段出现在材料文字中。它没有判断这段材料是否支持标题。反例在独立临时目录中构造，测试后删除。正常回放和导出都只保留原始正确样本。建议让研究者在提交进展时明确哪句话支持哪种状态，特别区分完成研发、送样、验证、量产准备、量产和交付。可用这一对反例复测。

### 2. 同一个工厂的三版投产计划仍有两版挂起

| 依据日期 | 当时所引资料能支持的判断 |
| --- | --- |
| 2020-05-15 | 计划 2024 年投产，拟采用 5 纳米工艺。[建设意向](https://pr.tsmc.com/english/news/2033) |
| 2022-12-06 | 一厂改为 N4，仍预计 2024 年投产，并举行设备到厂仪式。[项目更新](https://pr.tsmc.com/english/news/2977) |
| 2023-07-20 | 安装人力不足，预计推迟至 2025 年。[第二季度法说会第 6 页](https://investor.tsmc.com/schinese/encrypt/files/encrypt_file/reports/2023-07/7ec677062ca442e429b632ccd6d4f31ad53b1ce7/TSMC%202Q23%20Transcript.pdf#page=6) |
| 2025-01-16 | 本样本首次取得 2024 年第四季度进入 N4 量产的确认。[第四季度法说会第 5 页](https://investor.tsmc.com/schinese/encrypt/files/encrypt_file/reports/2025-01/84aeb15bbe33894365d33f52e027c5268ba95dcf/TSMC%204Q24%20Transcript.pdf#page=5) |
| 2025-07-17 | 再次提及同一量产季度，记作补证。[第二季度法说会第 5 页](https://investor.tsmc.com/english/encrypt/files/encrypt_file/reports/2025-07/1f4f86c935f1de837672a6973154e64b26bdae57/TSMC%2B2Q25%2BTranscript.pdf#page=5) |

[截止 2023 年末](az-2023.png)的列表有 5 条，最新是延期预期。[截止 2025 年 1 月 16 日](az-2025.png)的列表有 6 条，量产正确归到 2024 年。切换到[待跟进计划](az-pending.png)却仍列出早期两版排程。

进展只能通过 `checks` 指向一条计划，`replaces` 仅接受更正或撤回。三次预期均是当时有效的工业排程。建议显式关联同一厂区、同一里程碑的前后版本，只跟进最新一版，保留旧版用于回放。不能连带关闭同一项目中无关的扩产目标。

### 3. 截止日期只约束了部分界面

[2023 年底的实测画面](az-2023.png)中，列表和项目沿革均没有量产结论，顶部仍显示 2025 年有 2 条披露。按记录日回到入账前一天，列表为空，柱形仍显示次日 40 条。全局导航保留这一信息方便浏览，做盲测时会泄露未来披露的时间和数量。

浏览器收到的是完整数据。严格盲测应先按当时可获得的来源裁剪输入，再计算统计和关联，且只提供当时可见的文字。年表上的发生年是事后归纳，不能代替可得时间。

## 两个样本偏差

- 搜索 EUV，按发生年有 6 条。将披露截止日设到 2019 年底，列表只有 N7+ 量产公告。样本中 1998 年组建联盟、2006 年交付原型机、2010 年三星接收预生产系统、2012 年客户共同投资均引自 [ASML 2022 年回顾](https://www.asml.com/en/company/stories/2022/making-euv-lab-to-fab)。缺少同期出处会使系统在历史回放时看不到研发过程。应优先寻找同期披露，保留回顾文章自己的发表日期。
- [手机回放](ymtc.png)中，长江存储先[发布架构](https://www.ymtc.com/en/news/35.html)，再[宣布 64 层 TLC 量产](https://www.ymtc.com/en/news/30.html)，随后[公布 128 层 QLC 样品验证](https://www.ymtc.com/en/news/29.html)。三个阶段由制样时逐条判读。后一个型号处于验证阶段不说明前一个型号退出量产。最后一份网页标注 4 月 12 日，正文落款 4 月 13 日，采用较晚日期。

## 复现

在 MoonProp 根目录使用已有的 dist 版本。命令只在本地对样本运行，无需重新抓取外部资料。

```sh
moon run docs/project/semiconductor-history/replay.mbtx
tools/water-map/run.sh test
```

脚本构建当前数据工具，复制 dist 到专用测试目录，以空的研究日志开始，运行真实的 append、sync-app、validate、changes。入口为 `.tmp/semiconductor-history/public/index.html#clock=year`。复跑会重建这个测试副本。原有历史账本及 public 与 dist 两份数据文件在测试前后的摘要一致。

- 修复后 74 项测试通过。另行实跑的样本追加、反例拒绝、重复批次拒绝、重建一致性、日期和增量断言均通过。
- 40 条记录含 36 条进展、3 条计划、1 条补证。28 条材料有完整的来源日期，12 条缺失至少一个来源的明确披露日。40 条都在测试当天写入。CSV 按引用逐行展开，共 41 行数据，按编号去重为 40 条。
- 浏览器使用 1360 × 882 和 390 × 844 两种尺寸。上方复现脚本只检查归档和投影，界面行为另以浏览器操作和截图核对。研究记录中的量产等表述保留发布者口径，本轮没有独立检查实际出货。
