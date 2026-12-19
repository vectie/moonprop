///|
test "gate the procurement subject, not just the campus or generic IT" {
  for
    s in [
      "青岛市计量技术研究院计量标准器具（力学）中标公告",
      "服务器采购", "输电线路", "数据中心网络", "办公楼UPS", "半导体研究所食堂",
      "晶圆厂保洁", "刻蚀系统废标公告",
    ] {
    assert_false(@industry.focus_matches("both", s))
  }
  for
    s in [
      "算电结合平台", "数据中心液冷设备", "智算中心供配电",
      "算电协同试点",
    ] {
    assert_true(@industry.focus_matches("compute-power", s))
    assert_false(@industry.focus_matches("semiconductor", s))
  }
  assert_true(@industry.focus_matches("semiconductor", "半导体单晶制备"))
  assert_false(@industry.focus_matches("compute-power", "晶圆测试设备"))
  assert_false(@industry.focus_matches("other", "晶圆测试设备"))
}
