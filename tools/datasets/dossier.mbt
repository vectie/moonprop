///|
fn dossier(project : Json) -> Json {
  fn field(name : String) -> String {
    @rt.text(project, name)
  }
  fn fact(label : String, value : String, evidence : String) -> Json {
    { "label": label, "value": value, "evidence": evidence }
  }
  let ambiguous = field("location_match")
    is ("conflicting-address" | "related-name" | "sales-center")
  let location_evidence = if ambiguous { "conflicted" } else { "map-verified" }
  let state = if field("verification_status") == "conflicted" {
    "conflicted"
  } else {
    "submitted"
  }
  let status = match field("verification_status") {
    "partially-verified" => "部分核验"
    "conflicted" => "存在冲突"
    _ => "待核验"
  }
  let range = field("area_min_sqm") + "—" + field("area_max_sqm") + "㎡"
  let price = field("price_min_wan_sqm") +
    "—" +
    field("price_max_wan_sqm") +
    " 万元/㎡"
  let total = field("total_min_wan") + "—" + field("total_max_wan") + "万元"
  let area = field("district") + field("submarket")
  let overview = field("display_name") +
    "位于" +
    area +
    "，当前快照记录的面积段为" +
    range +
    "、参考总价为" +
    total +
    "，项目状态为“" +
    field("claimed_status") +
    "”。本档案把已提交市场信息、百度位置核验和待补规划字段分开呈现；当前整体证据状态为“" +
    status +
    "”。"
  let caution = if ambiguous {
    "当前地图点属于冲突地址、关联名称或营销中心，进入距离评分前必须替换为已核入口或宗地。"
  } else {
    "百度 POI 中心不是宗地、楼栋或入口边界，通勤与水系距离仍需用核验几何重算。"
  }
  {
    "format_version": "1.0",
    "overview": overview,
    "project_facts": [
      fact("开发商品牌", field("developer"), "submitted"),
      fact("项目位置", field("address"), location_evidence),
      fact("行政区", field("district"), "derived"),
      fact("板块", field("submarket"), "submitted"),
      fact("声称入市", field("claimed_launch"), "submitted"),
      fact("销售状态", field("claimed_status"), state),
      fact("产权年限", "待补权威资料", "unverified"),
      fact("交付标准", "待补权威资料", "unverified"),
      fact("物业公司", "待补权威资料", "unverified"),
    ],
    "land_planning": [
      fact("地块编号", "待补土地出让文件", "unverified"),
      fact("用地性质", "待补土地出让文件", "unverified"),
      fact("占地面积", "待补权威资料", "unverified"),
      fact("建筑面积", "待补权威资料", "unverified"),
      fact("容积率", "待补权威资料", "unverified"),
      fact("绿化率", "待补权威资料", "unverified"),
      fact("建筑控高", "待补报规资料", "unverified"),
      fact("住宅楼栋数", "待补报规资料", "unverified"),
      fact("总户数", "待补报规资料", "unverified"),
    ],
    "location_access": [
      fact("环线位置", "待核", "unverified"),
      fact("轨道交通", "待核站点与步行距离", "unverified"),
      fact("百度位置结果", field("address"), location_evidence),
      fact("位置匹配", field("location_match"), location_evidence),
      fact(
        "坐标用途", "POI中心仅用于地图定向，不代表宗地红线或入口",
        "derived",
      ),
    ],
    "product": [
      fact("主力面积段", range, "submitted"),
      fact("参考单价", price, "submitted"),
      fact("参考总价", total, "submitted"),
      fact("户型与朝向", field("layout_claim"), "submitted"),
      fact("梯户比", "待补楼栋表", "unverified"),
      fact("层高", "待补报规或交付资料", "unverified"),
      fact("外立面", "待补报规或开发商资料", "unverified"),
      fact("车位配比", "待补报规资料", "unverified"),
    ],
    "timeline": [
      {
        "date": field("claimed_launch"),
        "event": "来源所称入市节点",
        "detail": field("claimed_status"),
        "evidence": state,
      },
      {
        "date": field("location_checked_at"),
        "event": "百度 POI 核验",
        "detail": field("address") + "；" + field("location_match"),
        "evidence": location_evidence,
      },
      {
        "date": "2026-08-08",
        "event": "MoonProp 快照",
        "detail": "写入版本化候选数据；价格、库存、报规与户型仍需逐项复核",
        "evidence": "derived",
      },
    ],
    "strengths": [
      "面积与预算观察：" +
      range +
      "、" +
      total +
      "，与当前默认筛选存在区间交集。",
      "产品线索：" + field("layout_claim"),
      "地图可定向到" + area + "的百度 POI。",
    ],
    "risks": [
      field("verification_note"),
      "项目级价格和面积区间不能证明存在一套同时满足条件的实时可售房源。",
      caution,
    ],
    "next_checks": [
      "北京市住建委：核对项目、预售证、楼栋和可售房屋状态。",
      "土地与报规：补齐地块编号、占地、建面、容积率、控高、楼栋和户数。",
      "产品资料：补齐楼栋—户型分布、梯户比、层高、朝向、交付和物业信息。",
      "现场核验：确认入口、周边界面、噪声遮挡、楼间距和真实步行接驳。",
    ],
  }
}
