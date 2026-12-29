///|
fn filing(page : Int32, text : String) -> @industry.FabExcerpt {
  {
    site: "甲方工厂",
    field: "产能",
    scope: "规划",
    source: {
      issuer: "甲",
      title: "报告",
      date: "2026-01-01",
      url: "first",
      page,
      text,
      digest: "revision",
    },
  }
}

///|
test "repeated quotations, different subjects and physical page breaks" {
  let report = @industry.review_filing(
    [
      filing(1, "甲方工厂规划"),
      filing(1, "月产能5万片"),
      filing(3, "满负荷生产"),
      filing(4, "月产能5万片"),
    ],
    [
      "甲方工厂规\n划，月产能5万片", "", "满负荷生产", "甲方工厂调试中",
      "甲方工厂月产能5万片", "甲方工厂办公室",
    ],
  )
  assert_eq(report.checks.map(r => r.state), [
    "excerpt", "page", "context", "unmatched",
  ])
  assert_eq(report.checks[1].quote_pages, [1, 5])
  assert_eq(report.checks[1].site_pages, [1, 4, 5, 6])
  assert_eq(report.leads.length(), 1)
  assert_eq(report.leads[0].source.page, 5)
  assert_eq(report.leads[0].scope, "待复查")
}

///|
test "a quote cannot cross pages or borrow another filing's revision" {
  let x = filing(1, "规划年产")
  let result = @industry.review_filing([x], ["规划", "年产"])
  assert_eq(result.checks[0].state, "unmatched")
  try
    @industry.review_filing(
      [x, { ..x, source: { ..x.source, digest: "other", }, }],
      ["规划年产"],
    )
  catch {
    _ => return
  } noraise {
    _ => fail("mixed revision was accepted")
  }
}

///|
test "rank the same name hits with no target page or exact excerpt" {
  let pages = [
    "甲方工厂简介", "甲方工厂股东", "甲方工厂 年产能10万片",
    "设备搬入甲方工厂，试产准备", "乙方工厂已达产",
  ]
  let capacity = @industry.locate_fab("甲方工厂", "产能", pages)
  assert_eq(capacity.map(x => x.page), [3, 1, 2, 4])
  assert_eq(@industry.locate_fab("甲方工厂", "进度", pages)[0].page, 4)
  assert_true(@industry.locate_fab("丙方工厂", "进度", pages).is_empty())
}
