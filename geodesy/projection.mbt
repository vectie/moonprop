///|
let ll_bands : Array[Double] = [75, 60, 45, 30, 15, 0]

///|
let mc_bands : Array[Double] = [
  12890594.86, 8362377.87, 5591021, 3481989.83, 1678043.12, 0,
]

///|
let ll_to_mc : Array[Array[Double]] = [
  [
    -0.0015702102444, 111320.7020616939, 1704480524535203.0, -10338987376042340.0,
    26112667856603880.0, -35149669176653700.0, 26595700718403920.0, -10725012454188240.0,
    1800819912950474.0, 82.5,
  ],
  [
    0.0008277824516172526, 111320.7020463578, 647795574.6671607, -4082003173.641316,
    10774905663.51142, -15171875531.51559, 12053065338.62167, -5124939663.577472,
    913311935.9512032, 67.5,
  ],
  [
    0.00337398766765, 111320.7020202162, 4481351.045890365, -23393751.19931662, 79682215.47186455,
    -115964993.2797253, 97236711.15602145, -43661946.33752821, 8477230.501135234,
    52.5,
  ],
  [
    0.00220636496208, 111320.7020209128, 51751.86112841131, 3796837.749470245, 992013.7397791016,
    -1221952.21711287, 1340652.697009075, -620943.6990984312, 144416.9293806241,
    37.5,
  ],
  [
    -0.0003441963504368392, 111320.7020576856, 278.2353980772752, 2485758.690035394,
    6070.750963243378, 54821.18345352118, 9540.606633304236, -2710.55326746645, 1405.483844121726,
    22.5,
  ],
  [
    -0.0003218135878613132, 111320.7020701615, 0.00369383431289, 823725.6402795718,
    0.46104986909093, 2351.343141331292, 1.58060784298199, 8.77738589078284, 0.37238884252424,
    7.45,
  ],
]

///|
let mc_to_ll : Array[Array[Double]] = [
  [
    1.410526172116255e-8, 0.00000898305509648872, -1.9939833816331, 200.9824383106796,
    -187.2403703815547, 91.6087516669843, -23.38765649603339, 2.57121317296198, -0.03801003308653,
    17337981.2,
  ],
  [
    -7.435856389565537e-9, 0.000008983055097726239, -0.78625201886289, 96.32687599759846,
    -1.85204757529826, -59.36935905485877, 47.40033549296737, -16.50741931063887,
    2.28786674699375, 10260144.86,
  ],
  [
    -3.030883460898826e-8, 0.00000898305509983578, 0.30071316287616, 59.74293618442277,
    7.357984074871, -25.38371002664745, 13.45380521110908, -3.29883767235584, 0.32710905363475,
    6856817.37,
  ],
  [
    -1.981981304930552e-8, 0.000008983055099779535, 0.03278182852591, 40.31678527705741,
    0.65659298677277, -4.44255534477492, 0.85341911805263, 0.12923347998204, -0.04625736007561,
    4482777.06,
  ],
  [
    3.09191371068437e-9, 0.000008983055096812155, 0.00006995724062, 23.10934304144901,
    -0.00023663490511, -0.6321817810242, -0.00663494467273, 0.03430082397953, -0.00466043876332,
    2555164.4,
  ],
  [
    2.890871144776878e-9, 0.000008983055095805407, -3.068298e-8, 7.47137025468032,
    -0.00000353937994, -0.02145144861037, -0.00001234426596, 0.00010322952773, -0.00000323890364,
    826088.5,
  ],
]

///|
pub(all) struct Coordinate {
  lat : Double
  lng : Double
}

///|
const PI : Double = 3.141592653589793

///|
fn outside_china(p : Coordinate) -> Bool {
  p.lng < 72.004 || p.lng > 137.8347 || p.lat < 0.8293 || p.lat > 55.8271
}

///|
fn gcj(p : Coordinate) -> Coordinate {
  if outside_china(p) {
    return p
  }
  let x = p.lng - 105
  let y = p.lat - 35
  let wave : Double = (
      20.0 * @math.sin(6 * x * PI) + 20.0 * @math.sin(2 * x * PI)
    ) *
    2 /
    3
  let lat : Double = -100 +
    2 * x +
    3 * y +
    0.2 * y * y +
    0.1 * x * y +
    0.2 * x.abs().sqrt() +
    wave +
    (20.0 * @math.sin(y * PI) + 40.0 * @math.sin(y / 3 * PI)) * 2 / 3 +
    (160.0 * @math.sin(y / 12 * PI) + 320.0 * @math.sin(y * PI / 30)) * 2 / 3
  let lng : Double = 300 +
    x +
    2 * y +
    0.1 * x * x +
    0.1 * x * y +
    0.1 * x.abs().sqrt() +
    wave +
    (20.0 * @math.sin(x * PI) + 40.0 * @math.sin(x / 3 * PI)) * 2 / 3 +
    (150.0 * @math.sin(x / 12 * PI) + 300.0 * @math.sin(x / 30 * PI)) * 2 / 3
  let a = 6378245.0
  let ee = 0.006693421622965943
  let radians = p.lat / 180 * PI
  let sine = @math.sin(radians)
  let magic = 1.0 - ee * sine * sine
  let root = magic.sqrt()
  {
    lat: p.lat + lat * 180 / (a * (1 - ee) / (magic * root) * PI),
    lng: p.lng + lng * 180 / (a / root * @math.cos(radians) * PI),
  }
}

///|
fn inverse_gcj(point : Coordinate, dataset : Bool) -> Coordinate {
  if outside_china(point) {
    return point
  }
  let mut ymin = point.lat - 0.02
  let mut ymax = point.lat + 0.02
  let mut xmin = point.lng - 0.02
  let mut xmax = point.lng + 0.02
  let mut guess = point
  let tol = if dataset { 1.0e-8 } else { 1.0e-9 }
  for _ in 0..<(if dataset { 40 } else { 32 }) {
    guess = { lat: (ymin + ymax) / 2, lng: (xmin + xmax) / 2, }
    let projected = gcj(guess)
    let dy = projected.lat - point.lat
    let dx = projected.lng - point.lng
    if dy.abs() < tol && dx.abs() < tol {
      break
    }
    if dy > 0 {
      ymax = guess.lat
    } else {
      ymin = guess.lat
    }
    if dx > 0 {
      xmax = guess.lng
    } else {
      xmin = guess.lng
    }
  }
  guess
}

///|
fn mercator_polynomial(
  p : Coordinate,
  bands : Array[Double],
  factors : Array[Array[Double]],
) -> Coordinate {
  let mut index = 0
  while index + 1 < bands.length() && p.lat.abs() < bands[index] {
    index += 1
  }
  let f = factors[index]
  let x = f[0] + f[1] * p.lng.abs()
  let t = p.lat.abs() / f[9]
  let mut y = f[2]
  for i in 1..<7 {
    y += f[i + 2] * @math.pow(t, i.to_double())
  }
  { lat: if p.lat < 0 { -y } else { y }, lng: if p.lng < 0 { -x } else { x }, }
}

///|
fn bd09_shift(p : Coordinate, sign : Double) -> Coordinate {
  let factor = PI * 3000 / 180
  let z = @math.hypot(p.lng, p.lat) + sign * 0.00002 * @math.sin(p.lat * factor)
  let theta = @math.atan2(p.lat, p.lng) +
    sign * 0.000003 * @math.cos(p.lng * factor)
  { lat: z * @math.sin(theta), lng: z * @math.cos(theta), }
}

///|
pub fn wgs_to_baidu(p : Coordinate) -> Coordinate {
  let bd = bd09_shift(gcj(p), 1)
  let lng = bd.lng + 0.0065
  let normalized : Coordinate = {
    lat: (bd.lat + 0.006).min(74).max(-74),
    lng: lng - 360.0 * ((lng + 180) / 360).floor(),
  }
  mercator_polynomial(normalized, ll_bands, ll_to_mc)
}

///|
pub fn baidu_to_wgs(p : Coordinate, dataset~ : Bool = false) -> Coordinate {
  let bd = mercator_polynomial(p, mc_bands, mc_to_ll)
  inverse_gcj(
    bd09_shift({ lat: bd.lat - 0.006, lng: bd.lng - 0.0065, }, -1),
    dataset,
  )
}

///|
/// The flipped Leaflet row floors southern pixel coordinates.
pub fn baidu_row(y : Int32) -> Int32 {
  -y - 1
}
