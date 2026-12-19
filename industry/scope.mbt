///|
pub fn sector(title : String) -> String {
  if [
      "物业", "保洁", "办公家具", "食堂", "保安", "装修", "宣传",
      "更正", "废标", "终止", "撤销",
    ].any(k => title.contains(k)) {
    return ""
  }
  if [
      "晶圆", "光刻机", "刻蚀机", "刻蚀系统", "集成电路测试", "集成电路设计",
      "半导体单晶", "半导体材料", "半导体微区", "芯片封装", "芯片测试",
      "半导体设备",
    ].any(k => title.contains(k)) {
    "semiconductor"
  } else if title.contains("算电协同") ||
    title.contains("算电融合") ||
    title.contains("算电结合") ||
    (
      ["数据中心", "智算中心", "算力中心", "超算中心"].any(k => {
        title.contains(k)
      }) &&
      [
        "供电", "电能", "能耗", "储能", "绿电", "配电", "电源", "液冷",
        "UPS",
      ].any(k => title.contains(k))
    ) {
    "compute-power"
  } else {
    ""
  }
}
