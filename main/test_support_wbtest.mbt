///| Shared white-box fixture for search and geometry tests.

///|
fn fixture_system(
  id : String,
  name : String,
  category : String,
  inflows : Array[String],
  path : Array[Array[Double]],
) -> WaterSystem {
  {
    id,
    name,
    cat: category,
    km: 1.0,
    paths: [path],
    label: path[0],
    desc: name + " description",
    outflow: name + " outflow",
    inflows,
    sources: [],
    recharges: [],
    notes: "",
    approx: false,
  }
}

///|
fn fixture_data() -> WaterData {
  let categories : Map[String, CatInfo] = Map::from_array([
    (
      "trunk",
      { label: "主干河流", color: "#16456B", weight: 3.0, dash: "", },
    ),
    (
      "river",
      { label: "支流河道", color: "#2E6C9C", weight: 2.0, dash: "", },
    ),
    (
      "ext",
      { label: "境外衔接", color: "#6A87A2", weight: 1.0, dash: "3 3", },
    ),
  ])
  let root = fixture_system("root", "Root River", "trunk", ["upper"], [
    [0.0, 0.0],
    [0.0, 1.0],
  ])
  let upper = fixture_system("upper", "Upper River", "river", [], [
    [1.0, 0.0],
    [0.0, 0.0],
  ])
  let outside = fixture_system("outside", "External River", "ext", [], [
    [2.0, 0.0],
    [1.0, 0.0],
  ])
  let lake : Lake = {
    id: "lake",
    name: "Blue Lake",
    polys: [[[2.0, 2.0], [2.0, 3.0], [3.0, 3.0], [3.0, 2.0], [2.0, 2.0]]],
    label: [2.5, 2.5],
    cat: "lake",
    inflows: [],
    desc: "Blue Lake description",
    sources: [],
    recharges: [],
    outflow: "Blue Lake outflow",
    notes: "",
    approx: false,
  }
  {
    ring6: [[-1.0, -1.0], [-1.0, 4.0]],
    ring5: [],
    categories,
    systems: [root, upper, outside],
    lakes: [lake],
  }
}
