/* WGS-84 <-> Baidu BD-09MC projection bridge for the shared Leaflet map. */
window.BaiduProjectionBridge = (function () {
  var X_PI = Math.PI * 3000 / 180;
  var A = 6378245;
  var EE = 0.006693421622965943;
  var LL_BANDS = [75, 60, 45, 30, 15, 0];
  var MC_BANDS = [12890594.86, 8362377.87, 5591021, 3481989.83, 1678043.12, 0];
  var LL_TO_MC = [
    [-0.0015702102444, 111320.7020616939, 1704480524535203, -10338987376042340, 26112667856603880, -35149669176653700, 26595700718403920, -10725012454188240, 1800819912950474, 82.5],
    [0.0008277824516172526, 111320.7020463578, 647795574.6671607, -4082003173.641316, 10774905663.51142, -15171875531.51559, 12053065338.62167, -5124939663.577472, 913311935.9512032, 67.5],
    [0.00337398766765, 111320.7020202162, 4481351.045890365, -23393751.19931662, 79682215.47186455, -115964993.2797253, 97236711.15602145, -43661946.33752821, 8477230.501135234, 52.5],
    [0.00220636496208, 111320.7020209128, 51751.86112841131, 3796837.749470245, 992013.7397791016, -1221952.21711287, 1340652.697009075, -620943.6990984312, 144416.9293806241, 37.5],
    [-0.0003441963504368392, 111320.7020576856, 278.2353980772752, 2485758.690035394, 6070.750963243378, 54821.18345352118, 9540.606633304236, -2710.55326746645, 1405.483844121726, 22.5],
    [-0.0003218135878613132, 111320.7020701615, 0.00369383431289, 823725.6402795718, 0.46104986909093, 2351.343141331292, 1.58060784298199, 8.77738589078284, 0.37238884252424, 7.45]
  ];
  var MC_TO_LL = [
    [1.410526172116255e-8, 0.00000898305509648872, -1.9939833816331, 200.9824383106796, -187.2403703815547, 91.6087516669843, -23.38765649603339, 2.57121317296198, -0.03801003308653, 17337981.2],
    [-7.435856389565537e-9, 0.000008983055097726239, -0.78625201886289, 96.32687599759846, -1.85204757529826, -59.36935905485877, 47.40033549296737, -16.50741931063887, 2.28786674699375, 10260144.86],
    [-3.030883460898826e-8, 0.00000898305509983578, 0.30071316287616, 59.74293618442277, 7.357984074871, -25.38371002664745, 13.45380521110908, -3.29883767235584, 0.32710905363475, 6856817.37],
    [-1.981981304930552e-8, 0.000008983055099779535, 0.03278182852591, 40.31678527705741, 0.65659298677277, -4.44255534477492, 0.85341911805263, 0.12923347998204, -0.04625736007561, 4482777.06],
    [3.09191371068437e-9, 0.000008983055096812155, 0.00006995724062, 23.10934304144901, -0.00023663490511, -0.6321817810242, -0.00663494467273, 0.03430082397953, -0.00466043876332, 2555164.4],
    [2.890871144776878e-9, 0.000008983055095805407, -3.068298e-8, 7.47137025468032, -0.00000353937994, -0.02145144861037, -0.00001234426596, 0.00010322952773, -0.00000323890364, 826088.5]
  ];

  function transformLat(x, y) {
    var value = -100 + 2 * x + 3 * y + 0.2 * y * y + 0.1 * x * y + 0.2 * Math.sqrt(Math.abs(x));
    value += (20 * Math.sin(6 * x * Math.PI) + 20 * Math.sin(2 * x * Math.PI)) * 2 / 3;
    value += (20 * Math.sin(y * Math.PI) + 40 * Math.sin(y / 3 * Math.PI)) * 2 / 3;
    value += (160 * Math.sin(y / 12 * Math.PI) + 320 * Math.sin(y * Math.PI / 30)) * 2 / 3;
    return value;
  }

  function transformLng(x, y) {
    var value = 300 + x + 2 * y + 0.1 * x * x + 0.1 * x * y + 0.1 * Math.sqrt(Math.abs(x));
    value += (20 * Math.sin(6 * x * Math.PI) + 20 * Math.sin(2 * x * Math.PI)) * 2 / 3;
    value += (20 * Math.sin(x * Math.PI) + 40 * Math.sin(x / 3 * Math.PI)) * 2 / 3;
    value += (150 * Math.sin(x / 12 * Math.PI) + 300 * Math.sin(x / 30 * Math.PI)) * 2 / 3;
    return value;
  }

  function outOfChina(point) {
    return point.lng < 72.004 || point.lng > 137.8347 || point.lat < 0.8293 || point.lat > 55.8271;
  }

  function wgs84ToGcj02(point) {
    if (outOfChina(point)) return { lat: point.lat, lng: point.lng };
    var dLat = transformLat(point.lng - 105, point.lat - 35);
    var dLng = transformLng(point.lng - 105, point.lat - 35);
    var radLat = point.lat / 180 * Math.PI;
    var magic = Math.sin(radLat);
    magic = 1 - EE * magic * magic;
    var sqrtMagic = Math.sqrt(magic);
    dLat = dLat * 180 / ((A * (1 - EE)) / (magic * sqrtMagic) * Math.PI);
    dLng = dLng * 180 / (A / sqrtMagic * Math.cos(radLat) * Math.PI);
    return { lat: point.lat + dLat, lng: point.lng + dLng };
  }

  function gcj02ToWgs84Exact(point) {
    if (outOfChina(point)) return { lat: point.lat, lng: point.lng };
    var minLat = point.lat - 0.02;
    var maxLat = point.lat + 0.02;
    var minLng = point.lng - 0.02;
    var maxLng = point.lng + 0.02;
    var guess = point;
    for (var index = 0; index < 32; index += 1) {
      guess = { lat: (minLat + maxLat) / 2, lng: (minLng + maxLng) / 2 };
      var projected = wgs84ToGcj02(guess);
      var dLat = projected.lat - point.lat;
      var dLng = projected.lng - point.lng;
      if (Math.abs(dLat) < 1e-9 && Math.abs(dLng) < 1e-9) break;
      if (dLat > 0) maxLat = guess.lat; else minLat = guess.lat;
      if (dLng > 0) maxLng = guess.lng; else minLng = guess.lng;
    }
    return guess;
  }

  function gcj02ToBd09(point) {
    var z = Math.sqrt(point.lng * point.lng + point.lat * point.lat) + 0.00002 * Math.sin(point.lat * X_PI);
    var theta = Math.atan2(point.lat, point.lng) + 0.000003 * Math.cos(point.lng * X_PI);
    return { lat: z * Math.sin(theta) + 0.006, lng: z * Math.cos(theta) + 0.0065 };
  }

  function bd09ToGcj02(point) {
    var x = point.lng - 0.0065;
    var y = point.lat - 0.006;
    var z = Math.sqrt(x * x + y * y) - 0.00002 * Math.sin(y * X_PI);
    var theta = Math.atan2(y, x) - 0.000003 * Math.cos(x * X_PI);
    return { lat: z * Math.sin(theta), lng: z * Math.cos(theta) };
  }

  function convert(point, factor) {
    var x = factor[0] + factor[1] * Math.abs(point.lng);
    var ratio = Math.abs(point.lat) / factor[9];
    var y = factor[2];
    for (var power = 1; power <= 6; power += 1) y += factor[power + 2] * Math.pow(ratio, power);
    return {
      lat: point.lat < 0 ? -y : y,
      lng: point.lng < 0 ? -x : x
    };
  }

  function bd09ToMercator(point) {
    var normalized = {
      lat: Math.max(-74, Math.min(74, point.lat)),
      lng: ((point.lng + 180) % 360 + 360) % 360 - 180
    };
    var factor = LL_TO_MC[LL_TO_MC.length - 1];
    for (var index = 0; index < LL_BANDS.length; index += 1) {
      if (Math.abs(normalized.lat) >= LL_BANDS[index]) {
        factor = LL_TO_MC[index];
        break;
      }
    }
    return convert(normalized, factor);
  }

  function mercatorToBd09(point) {
    var factor = MC_TO_LL[MC_TO_LL.length - 1];
    for (var index = 0; index < MC_BANDS.length; index += 1) {
      if (Math.abs(point.lat) >= MC_BANDS[index]) {
        factor = MC_TO_LL[index];
        break;
      }
    }
    return convert(point, factor);
  }

  function wgs84ToBd09(point) {
    return gcj02ToBd09(wgs84ToGcj02(point));
  }

  function bd09ToWgs84(point) {
    return gcj02ToWgs84Exact(bd09ToGcj02(point));
  }

  function wgs84ToBd09Mc(point) {
    return bd09ToMercator(wgs84ToBd09(point));
  }

  function bd09McToWgs84(point) {
    return bd09ToWgs84(mercatorToBd09(point));
  }

  return {
    wgs84ToBd09: wgs84ToBd09,
    bd09ToWgs84: bd09ToWgs84,
    bd09ToMercator: bd09ToMercator,
    mercatorToBd09: mercatorToBd09,
    wgs84ToBd09Mc: wgs84ToBd09Mc,
    bd09McToWgs84: bd09McToWgs84
  };
})();
