/* 六环水系溯源 · 地图胶水层（Leaflet 绘制，逻辑由 MoonBit 侧驱动） */
window.WaterGlue = (function () {
  var HL = '#0033CC';
  var MAJOR_LABELS = new Set(['wenyu', 'beiyun', 'qinghe', 'bahe', 'tonghui', 'liangshui', 'jingmi', 'kunyu', 'yongdingyin', 'nanchang', 'nanhaocheng', 'beihaocheng', 'xiaotaihou', 'lianhua', 'renminqu']);
  var ARROW_MAJOR = new Set(['wenyu', 'beiyun', 'qinghe', 'bahe', 'tonghui', 'liangshui', 'jingmi', 'kunyu', 'yongdingyin', 'xinfeng', 'xiaotaihou', 'lianhua']);
  var EXT_MAP = { jingmi: 'jingmi_ext', wenyu: 'wenyu_ext', yongdingyin: 'yongyin_ext' };

  var map = null, data = null, propertyData = null, resaleData = null;
  var sysById = {}, lakeById = {};
  var baseLines = {}, baseLakes = {};
  var arrowLayer, srcLayer, recLayer, hlGroup, snapLayer, labelZoomLayer;
  var propertyLayer, propertyCoverLayer, propertyById = {}, propertyMarkers = {}, propertyCovers = {};
  var resaleLayer, resaleById = {}, resaleMarkers = {};
  var baseTileLayer;
  var visiblePropertyIds = new Set();
  var currentSel = null;
  var selectedProperty = null;
  var selectedResale = null;
  var currentMode = 'water';
  var layersBuilt = false;

  function escapeHtml(value) {
    return String(value == null ? '' : value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function safeColor(value, fallback) {
    return /^#[0-9a-f]{6}$/i.test(String(value || '')) ? value : fallback;
  }

  function propertyLaunchInfo(project) {
    var claimedLaunch = String(project.claimed_launch || '');
    var claimedStatus = String(project.claimed_status || '');
    var yearMatch = claimedLaunch.match(/(?:^|\D)(20\d{2})(?:\D|$)/);
    var year = yearMatch ? yearMatch[1] : '';
    var snapshotMonth = String((propertyData && propertyData.captured_at) || '').slice(0, 7);
    var claimedMonthMatch = claimedLaunch.match(/^(20\d{2})-(0[1-9]|1[0-2])/);
    var futureDated = claimedMonthMatch && snapshotMonth && claimedMonthMatch[0] > snapshotMonth;
    var notOpened = /尚未开盘|未开盘|待开盘|即将开盘/.test(claimedStatus) || futureDated;
    if (notOpened) {
      return { key: 'not-opened', label: '尚未开盘', stroke: '#FF8DB8', fill: '#F03E7A' };
    }
    var palettes = {
      '2024': { stroke: '#62F5D8', fill: '#00BFA6' },
      '2025': { stroke: '#8DCCFF', fill: '#168BE8' },
      '2026': { stroke: '#D8B4FF', fill: '#9B5DE5' }
    };
    var palette = palettes[year] || { stroke: '#D0D7DE', fill: '#7D8893' };
    return { key: year || 'other', label: year ? year + '年开盘' : '开盘年份待核', stroke: palette.stroke, fill: palette.fill };
  }

  function resaleYearColor(year) {
    if (year <= 2016) return '#d97706';
    if (year <= 2018) return '#ea580c';
    if (year <= 2020) return '#c026d3';
    if (year <= 2021) return '#7c3aed';
    if (year <= 2022) return '#2563eb';
    return '#0891b2';
  }

  function routeState() {
    var params = new URL(window.location.href).searchParams;
    return {
      mode: ['property', 'resale'].indexOf(params.get('mode')) >= 0 ? params.get('mode') : 'water',
      query: params.get('q') || '',
      selected: params.get('water') || '',
      propertyQuery: params.get('pq') || '',
      propertySelected: params.get('property') || '',
      district: params.get('district') || '',
      minArea: params.get('min_area') || '100',
      maxTotal: params.get('max_total') || '1000',
      evidence: params.get('evidence') || 'all'
    };
  }

  function updateRoute(mode, waterQuery, waterSelected, propertyQuery, propertySelected, district, minArea, maxTotal, evidence, push) {
    var url = new URL(window.location.href);
    if (mode === 'property' || mode === 'resale') url.searchParams.set('mode', mode); else url.searchParams.delete('mode');
    if (waterQuery) url.searchParams.set('q', waterQuery); else url.searchParams.delete('q');
    if (waterSelected) url.searchParams.set('water', waterSelected); else url.searchParams.delete('water');
    if (propertyQuery) url.searchParams.set('pq', propertyQuery); else url.searchParams.delete('pq');
    if (propertySelected) url.searchParams.set('property', propertySelected); else url.searchParams.delete('property');
    if (district) url.searchParams.set('district', district); else url.searchParams.delete('district');
    if (minArea && minArea !== '100') url.searchParams.set('min_area', minArea); else url.searchParams.delete('min_area');
    if (maxTotal && maxTotal !== '1000') url.searchParams.set('max_total', maxTotal); else url.searchParams.delete('max_total');
    if (evidence && evidence !== 'all') url.searchParams.set('evidence', evidence); else url.searchParams.delete('evidence');
    var next = url.pathname + url.search + url.hash;
    if (push) window.history.pushState({}, '', next);
    else window.history.replaceState({}, '', next);
  }

  window.addEventListener('popstate', function () {
    var state = routeState();
    if (window.__wm_route) {
      window.__wm_route(
        state.mode,
        state.query,
        state.selected,
        state.propertyQuery,
        state.propertySelected,
        state.district,
        state.minArea,
        state.maxTotal,
        state.evidence
      );
    }
  });

  /* ---------- 几何工具 ---------- */
  function downstreamOf(id) {
    var out = [];
    data.systems.forEach(function (s) { if (s.inflows.indexOf(id) >= 0) out.push(s.id); });
    data.lakes.forEach(function (l) { if (l.inflows.indexOf(id) >= 0) out.push(l.id); });
    return out;
  }
  var orientCache = {};
  function orientedPaths(id) {
    if (orientCache[id]) return orientCache[id];
    var sys = sysById[id];
    if (!sys) return [];
    var downPts = [];
    downstreamOf(id).forEach(function (d) {
      var ds = sysById[d];
      if (ds) ds.paths.forEach(function (p) { p.forEach(function (q) { downPts.push(q); }); });
    });
    var res = sys.paths.map(function (path) {
      if (path.length < 2) return path;
      var a = path[0], b = path[path.length - 1];
      if (downPts.length > 0) {
        var near = function (p) {
          var m = 1e18;
          downPts.forEach(function (q) {
            var d = (q[0] - p[0]) * (q[0] - p[0]) + (q[1] - p[1]) * 0.79 * (q[1] - p[1]) * 0.79;
            if (d < m) m = d;
          });
          return m;
        };
        return near(a) < near(b) ? path.slice().reverse() : path;
      }
      return a[0] < b[0] ? path.slice().reverse() : path;
    });
    orientCache[id] = res;
    return res;
  }
  function segLen(a, b) { return Math.hypot((b[0] - a[0]) * 111, (b[1] - a[1]) * 88); }
  function arrowsFor(paths, stepKm) {
    var out = [];
    paths.forEach(function (path) {
      if (path.length < 2) return;
      var acc = stepKm * 0.6;
      for (var i = 0; i < path.length - 1; i++) {
        var a = path[i], b = path[i + 1];
        var len = segLen(a, b);
        if (len < 1e-6) continue;
        while (acc <= len) {
          var t = acc / len;
          out.push({
            pt: [a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t],
            angle: Math.atan2((b[1] - a[1]) * 88, (b[0] - a[0]) * 111) * 180 / Math.PI
          });
          acc += stepKm;
        }
        acc -= len;
      }
    });
    return out;
  }

  /* ---------- 初始化 ---------- */
  function init(elId) {
    var tries = 0;
    (function waitEl() {
      var el = document.getElementById(elId);
      if (!el) {
        if (tries++ < 200) return setTimeout(waitEl, 50);
        return;
      }
      buildMap(el);
    })();
  }

  function buildMap(el) {
    var projectionBridge = window.BaiduProjectionBridge;
    var baiduProjection = {
      bounds: L.bounds([-20037726.37, -12474104.17], [20037726.37, 12474104.17]),
      project: function (latlng) {
        var point = projectionBridge.wgs84ToBd09Mc({ lat: latlng.lat, lng: latlng.lng });
        return L.point(point.lng, point.lat);
      },
      unproject: function (point) {
        var latlng = projectionBridge.bd09McToWgs84({ lat: point.y, lng: point.x });
        return L.latLng(latlng.lat, latlng.lng);
      }
    };
    var baiduCrs = L.extend({}, L.CRS.Earth, {
      code: 'BD:09-WGS84-BRIDGE',
      projection: baiduProjection,
      transformation: new L.Transformation(1, 0, -1, 0),
      scale: function (zoom) { return Math.pow(2, zoom - 18); },
      zoom: function (scale) { return Math.log(scale) / Math.LN2 + 18; },
      infinite: true
    });
    var BaiduNormalTileLayer = L.TileLayer.extend({
      getTileUrl: function (coords) {
        return L.Util.template(this._url, L.extend({}, this.options, {
          r: L.Browser.retina ? '@2x' : '',
          s: this._getSubdomain(coords),
          x: coords.x,
          // Leaflet floors the north-positive Baidu pixel Y after our axis flip.
          // Negating that row produces ceil(Y); Baidu's grid needs floor(Y),
          // so move back one row. Without this correction every overlay is
          // displaced by exactly one 256px tile at every zoom level.
          y: -coords.y - 1,
          z: this._getZoomForUrl()
        }));
      }
    });
    map = L.map(el, {
      center: [39.905, 116.42], zoom: 11, minZoom: 10, maxZoom: 16,
      crs: baiduCrs, zoomControl: false, attributionControl: true, preferCanvas: true, fadeAnimation: false
    });
    map.attributionControl.setPrefix(false);
    map.attributionControl.addAttribution('水系几何: OSM | 新房: 百度地图 POI | 二手小区: Google/OSM/板块近似定位线索 | 底图: © 2026 Baidu');
    L.control.zoom({ position: 'bottomright' }).addTo(map);
    baseTileLayer = new BaiduNormalTileLayer('https://maponline{s}.bdimg.com/tile/?qt=vtile&x={x}&y={y}&z={z}&styles=pl&scaler=1&udt=20260809', {
      subdomains: '0123', minZoom: 3, maxZoom: 18, noWrap: true, opacity: 1,
      className: 'baidu-normal-tiles', attribution: '© Baidu - GS(2025)4125号'
    });
    var tileWarning = document.createElement('div');
    tileWarning.className = 'tile-warning';
    tileWarning.setAttribute('role', 'status');
    tileWarning.textContent = '底图服务暂时不可用，水系图层仍可浏览。';
    el.appendChild(tileWarning);
    baseTileLayer.on('tileerror', function () { tileWarning.classList.add('is-visible'); });
    baseTileLayer.on('tileload', function () { tileWarning.classList.remove('is-visible'); });
    baseTileLayer.addTo(map);

    ['ringPane', 'waterPane', 'arrowPane', 'markPane', 'hlPane', 'snapPane', 'propertyGlassPane', 'propertyPane'].forEach(function (p, i) {
      map.createPane(p);
      map.getPane(p).style.zIndex = String([399, 410, 430, 450, 460, 470, 485, 490][i]);
    });
    map.createPane('resalePane');
    map.getPane('resalePane').style.zIndex = '495';

    propertyCoverLayer = L.layerGroup().addTo(map);
    propertyLayer = L.layerGroup().addTo(map);
    resaleLayer = L.layerGroup().addTo(map);

    maybeBuildLayers();
    maybeBuildPropertyLayers();
    maybeBuildResaleLayers();
    setMode(routeState().mode);

    map.on('click', function (e) {
      if (currentMode === 'water' && window.__wm_click) {
        window.__wm_click(e.latlng.lat, e.latlng.lng);
      }
    });
    map.on('zoomend', function () {
      var z = map.getZoom();
      map.getContainer().classList.toggle('z12', z >= 12);
      if (z >= 12) { if (!map.hasLayer(labelZoomLayer)) map.addLayer(labelZoomLayer); }
      else labelZoomLayer.remove();
      rebuildArrows(z);
    });
    setTimeout(function () { map.invalidateSize(); }, 80);
    if (window.ResizeObserver) {
      new ResizeObserver(function () { map.invalidateSize({ pan: false }); }).observe(el);
    }
  }

  function setData(raw) {
    var parsed;
    try {
      parsed = JSON.parse(raw);
    } catch (error) {
      console.error('MoonProp map data was rejected.', error);
      return;
    }
    if (!parsed || !Array.isArray(parsed.systems) || !Array.isArray(parsed.lakes)) return;
    data = parsed;
    sysById = {};
    lakeById = {};
    orientCache = {};
    data.systems.forEach(function (system) { sysById[system.id] = system; });
    data.lakes.forEach(function (lake) { lakeById[lake.id] = lake; });
    maybeBuildLayers();
  }

  function setPropertyData(raw) {
    var parsed;
    try {
      parsed = JSON.parse(raw);
    } catch (error) {
      console.error('MoonProp property data was rejected.', error);
      return;
    }
    if (!parsed || !Array.isArray(parsed.projects)) return;
    propertyData = parsed;
    propertyById = {};
    parsed.projects.forEach(function (project) { propertyById[project.id] = project; });
    if (visiblePropertyIds.size === 0) {
      visiblePropertyIds = new Set(parsed.projects.map(function (project) { return project.id; }));
    }
    maybeBuildPropertyLayers();
  }

  function setResaleData(raw) {
    var parsed;
    try {
      parsed = JSON.parse(raw);
    } catch (error) {
      console.error('MoonProp resale data was rejected.', error);
      return;
    }
    if (!parsed || !Array.isArray(parsed.communities)) return;
    resaleData = parsed;
    resaleById = {};
    parsed.communities.forEach(function (community) { resaleById[community.id] = community; });
    maybeBuildResaleLayers();
  }

  function maybeBuildLayers() {
    if (!map || !data || layersBuilt) return;
    layersBuilt = true;
    buildLayers();
    if (currentSel) applySelection(currentSel.id, currentSel.chain, currentSel.snap);
  }

  function maybeBuildPropertyLayers() {
    if (!map || !propertyData || !propertyLayer || !propertyCoverLayer) return;
    propertyLayer.clearLayers();
    propertyCoverLayer.clearLayers();
    propertyMarkers = {};
    propertyCovers = {};
    propertyData.projects.forEach(function (project) {
      if (!Array.isArray(project.location) || project.location.length !== 2) return;
      var status = ['partially-verified', 'unverified', 'conflicted'].indexOf(project.verification_status) >= 0
        ? project.verification_status
        : 'unverified';
      var launch = propertyLaunchInfo(project);
      var displayName = project.display_name || project.name;
      var siteCover = L.circle(project.location, {
        radius: Number.isFinite(project.cover_radius_m) ? project.cover_radius_m : 180,
        color: launch.stroke,
        weight: 2,
        opacity: 0.92,
        fillColor: launch.fill,
        fillOpacity: 0.34,
        className: 'property-glass property-glass-launch-' + launch.key,
        pane: 'propertyGlassPane',
        interactive: true
      });
      siteCover.bindTooltip(escapeHtml(launch.label + ' · ' + displayName), {
        direction: 'center',
        className: 'property-glass-tooltip'
      });
      siteCover.on('click', function (event) {
        if (event && event.originalEvent) L.DomEvent.stopPropagation(event.originalEvent);
        if (window.__wm_property_click) window.__wm_property_click(project.id);
      });
      var coverGroup = L.layerGroup([siteCover]);
      var html = '<div class="property-pin property-pin-' + status + ' property-pin-launch-' + escapeHtml(launch.key) + '" data-property-id="' + escapeHtml(project.id) + '">' +
        '<span class="property-pin-dot"></span>' +
        '<span class="property-pin-label"><b>' + escapeHtml(launch.label) + '</b> · ' + escapeHtml(displayName) + '</span>' +
        '</div>';
      var marker = L.marker(project.location, {
        icon: L.divIcon({ className: 'property-pin-wrap', html: html, iconSize: [150, 30], iconAnchor: [15, 15] }),
        interactive: true,
        keyboard: true,
        title: launch.label + '；' + displayName + '（百度POI定位；彩色范围为视觉示意）',
        alt: launch.label + '；' + displayName,
        pane: 'propertyPane',
        riseOnHover: true
      });
      marker.on('click', function (event) {
        if (event && event.originalEvent) L.DomEvent.stopPropagation(event.originalEvent);
        if (window.__wm_property_click) window.__wm_property_click(project.id);
      });
      propertyCovers[project.id] = { group: coverGroup, site: siteCover };
      propertyMarkers[project.id] = marker;
      if (visiblePropertyIds.has(project.id)) {
        propertyCoverLayer.addLayer(coverGroup);
        propertyLayer.addLayer(marker);
      }
    });
    updatePropertyMarkerState();
    if (selectedProperty && currentMode === 'property') {
      focusProperty(selectedProperty, false);
    }
  }

  function maybeBuildResaleLayers() {
    if (!map || !resaleData || !resaleLayer) return;
    resaleLayer.clearLayers();
    resaleMarkers = {};
    resaleData.communities.forEach(function (community) {
      if (!Array.isArray(community.location) || community.location.length !== 2) return;
      var years = Array.isArray(community.qualifying_completion_years) ? community.qualifying_completion_years : [];
      var excluded = Array.isArray(community.excluded_completion_years) ? community.excluded_completion_years : [];
      var firstYear = years.length ? years[0] : 2016;
      var yearLabel = years.join('/');
      var mixed = excluded.length > 0;
      var color = resaleYearColor(firstYear);
      var html = '<div class="resale-pin' + (mixed ? ' is-mixed' : '') + '" style="--resale-color:' + color + '" data-resale-id="' + escapeHtml(community.id) + '">' +
        '<span class="resale-pin-dot"><b>' + escapeHtml(firstYear) + '</b></span>' +
        '<span class="resale-pin-label"><b>' + escapeHtml(yearLabel) + '年</b> · ' + escapeHtml(community.name) + (mixed ? ' · 仅部分符合' : '') + '</span>' +
        '</div>';
      var marker = L.marker(community.location, {
        icon: L.divIcon({ className: 'resale-pin-wrap', html: html, iconSize: [174, 34], iconAnchor: [17, 17] }),
        interactive: true,
        keyboard: true,
        title: yearLabel + '年竣工部分；' + community.name + (mixed ? '；更早年份部分已排除' : ''),
        alt: community.name + '，合格竣工年' + yearLabel,
        pane: 'resalePane',
        riseOnHover: true
      });
      marker.on('click', function (event) {
        if (event && event.originalEvent) L.DomEvent.stopPropagation(event.originalEvent);
        if (window.__wm_resale_click) window.__wm_resale_click(community.id);
      });
      resaleMarkers[community.id] = marker;
      resaleLayer.addLayer(marker);
    });
    updateResaleMarkerState();
    if (selectedResale && currentMode === 'resale') focusResale(selectedResale, false);
  }

  function updateResaleMarkerState() {
    Object.keys(resaleMarkers).forEach(function (id) {
      var element = resaleMarkers[id].getElement();
      if (element) element.classList.toggle('is-selected', id === selectedResale);
    });
  }

  function updatePropertyMarkerState() {
    Object.keys(propertyMarkers).forEach(function (id) {
      var marker = propertyMarkers[id];
      var element = marker.getElement();
      if (element) element.classList.toggle('is-selected', id === selectedProperty);
    });
    Object.keys(propertyCovers).forEach(function (id) {
      var cover = propertyCovers[id];
      var selected = id === selectedProperty;
      cover.site.setStyle({
        weight: selected ? 4 : 2,
        fillOpacity: selected ? 0.58 : 0.34,
        opacity: selected ? 1 : 0.92
      });
      if (selected) {
        cover.site.bringToFront();
      }
    });
  }

  function filterProperties(idsJson) {
    var ids;
    try {
      ids = JSON.parse(idsJson);
    } catch (error) {
      ids = [];
    }
    if (!Array.isArray(ids)) ids = [];
    visiblePropertyIds = new Set(ids.filter(function (id) { return typeof id === 'string'; }));
    if (!propertyLayer) return;
    Object.keys(propertyMarkers).forEach(function (id) {
      var marker = propertyMarkers[id];
      var cover = propertyCovers[id];
      if (visiblePropertyIds.has(id)) {
        if (!propertyLayer.hasLayer(marker)) propertyLayer.addLayer(marker);
        if (cover && !propertyCoverLayer.hasLayer(cover.group)) propertyCoverLayer.addLayer(cover.group);
      } else {
        if (propertyLayer.hasLayer(marker)) propertyLayer.removeLayer(marker);
        if (cover && propertyCoverLayer.hasLayer(cover.group)) propertyCoverLayer.removeLayer(cover.group);
      }
    });
    updatePropertyMarkerState();
  }

  function setMode(mode) {
    currentMode = mode === 'property' || mode === 'resale' ? mode : 'water';
    if (!map) return;
    map.getContainer().classList.toggle('mode-property', currentMode === 'property');
    map.getContainer().classList.toggle('mode-resale', currentMode === 'resale');
    if (currentMode === 'property') {
      var routedProject = selectedProperty ? propertyById[selectedProperty] : null;
      if (routedProject && Array.isArray(routedProject.location)) {
        map.setView(routedProject.location, 15, { animate: false });
      } else {
        map.setView([39.96, 116.40], 10, { animate: false });
      }
    } else if (currentMode === 'resale') {
      var routedCommunity = selectedResale ? resaleById[selectedResale] : null;
      if (routedCommunity && Array.isArray(routedCommunity.location)) {
        map.setView(routedCommunity.location, 14, { animate: false });
      } else {
        map.setView([40.0, 116.43], 10, { animate: false });
      }
    } else {
      map.setView([39.905, 116.42], 11, { animate: false });
    }
  }

  function focusProperty(id, animate) {
    var project = propertyById[id];
    if (!project || !map) return;
    var marker = propertyMarkers[id];
    if (marker && propertyLayer && !propertyLayer.hasLayer(marker)) propertyLayer.addLayer(marker);
    var cover = propertyCovers[id];
    if (cover && propertyCoverLayer && !propertyCoverLayer.hasLayer(cover.group)) propertyCoverLayer.addLayer(cover.group);
    updatePropertyMarkerState();
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (animate && !reduceMotion) {
      map.flyTo(project.location, Math.max(map.getZoom(), 15), { animate: true, duration: 0.65 });
    } else {
      map.setView(project.location, Math.max(map.getZoom(), 15), { animate: false });
    }
  }

  function selectProperty(id) {
    selectedProperty = id;
    focusProperty(id, true);
  }

  function clearProperty() {
    selectedProperty = null;
    updatePropertyMarkerState();
  }

  function focusResale(id, animate) {
    var community = resaleById[id];
    if (!community || !map) return;
    updateResaleMarkerState();
    var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
    if (animate && !reduceMotion) {
      map.flyTo(community.location, Math.max(map.getZoom(), 14), { animate: true, duration: 0.65 });
    } else {
      map.setView(community.location, Math.max(map.getZoom(), 14), { animate: false });
    }
  }

  function selectResale(id) {
    selectedResale = id;
    focusResale(id, true);
  }

  function clearResale() {
    selectedResale = null;
    updateResaleMarkerState();
  }

  function buildLayers() {
    /* 环线 */
    L.polyline(data.ring6, { color: '#111', weight: 1.4, opacity: 0.5, pane: 'ringPane', interactive: false }).addTo(map);
    data.ring5.forEach(function (ch) {
      L.polyline(ch, { color: '#707070', weight: 1, opacity: 0.35, dashArray: '3 5', pane: 'ringPane', interactive: false }).addTo(map);
    });
    L.marker([39.745, 116.595], {
      icon: L.divIcon({ className: 'ring-label', html: '六环路', iconSize: [60, 16] }),
      interactive: false, pane: 'markPane'
    }).addTo(map);

    labelZoomLayer = L.layerGroup();
    arrowLayer = L.layerGroup();
    srcLayer = L.layerGroup();
    recLayer = L.layerGroup();
    hlGroup = L.layerGroup();
    snapLayer = L.layerGroup();

    /* 湖泊 */
    data.lakes.forEach(function (l) {
      var polys = [];
      l.polys.forEach(function (ring) {
        polys.push(L.polygon(ring, {
          color: '#7FA0C2', weight: 1, opacity: 0.9,
          fillColor: '#A9C6DF', fillOpacity: 0.75,
          pane: 'waterPane', interactive: false
        }).addTo(map));
      });
      baseLakes[l.id] = polys;
      if (l.label && l.label.length >= 2) {
        L.marker(l.label, {
          icon: L.divIcon({ className: 'lake-label', html: escapeHtml(l.name), iconSize: [80, 16], iconAnchor: [40, 8] }),
          interactive: false, pane: 'markPane'
        }).addTo(map);
      }
    });

    /* 河道 */
    data.systems.forEach(function (s) {
      var cat = data.categories[s.cat] || { color: '#2E6C9C', weight: 3 };
      var lineColor = safeColor(cat.color, '#2E6C9C');
      var lines = [];
      s.paths.forEach(function (path) {
        lines.push(L.polyline(path, {
          color: lineColor, weight: cat.weight, opacity: 0.92,
          dashArray: cat.dash || undefined, lineCap: 'butt',
          pane: 'waterPane', interactive: false
        }).addTo(map));
      });
      baseLines[s.id] = lines;
      if (s.cat !== 'ext' && s.label && s.label.length >= 2) {
        var minor = !MAJOR_LABELS.has(s.id);
        var m = L.marker(s.label, {
          icon: L.divIcon({
            className: minor ? 'river-label minor' : 'river-label',
            html: escapeHtml(s.name), iconSize: [90, 16], iconAnchor: [45, 8]
          }),
          interactive: false, pane: 'markPane'
        });
        if (minor) labelZoomLayer.addLayer(m); else m.addTo(map);
      }
    });

    rebuildArrows(map.getZoom());
    rebuildMarkers();
    map.addLayer(arrowLayer);
    map.addLayer(srcLayer);
    map.addLayer(recLayer);
    map.addLayer(hlGroup);
    map.addLayer(snapLayer);
  }

  function rebuildArrows(zoom) {
    if (!data) return;
    arrowLayer.clearLayers();
    data.systems.forEach(function (s) {
      if (s.km < 1.2 || s.cat === 'ext') return;
      var minor = !ARROW_MAJOR.has(s.id);
      if (minor && zoom < 12) return;
      var cat = data.categories[s.cat] || { color: '#2E6C9C' };
      var arrowColor = safeColor(cat.color, '#2E6C9C');
      var step = s.km > 20 ? 4.5 : s.km > 8 ? 3.2 : 2.2;
      arrowsFor(orientedPaths(s.id), step).forEach(function (a) {
        var html = '<svg width="16" height="16" viewBox="0 0 16 16" style="transform:rotate(' + a.angle + 'deg)">' +
          '<path d="M8 2 L13 13 L8 10 L3 13 Z" fill="' + arrowColor + '" fill-opacity="0.85"/></svg>';
        arrowLayer.addLayer(L.marker(a.pt, {
          icon: L.divIcon({ className: 'flow-arrow', html: html, iconSize: [16, 16], iconAnchor: [8, 8] }),
          interactive: false, pane: 'arrowPane', keyboard: false
        }));
      });
    });
  }

  function rebuildMarkers() {
    var seen = new Set();
    var all = [];
    data.systems.forEach(function (s) {
      (s.sources || []).forEach(function (x) { all.push({ eid: s.id, kind: 'src', m: x }); });
      (s.recharges || []).forEach(function (x) { all.push({ eid: s.id, kind: 'rec', m: x }); });
    });
    data.lakes.forEach(function (l) {
      (l.sources || []).forEach(function (x) { all.push({ eid: l.id, kind: 'src', m: x }); });
      (l.recharges || []).forEach(function (x) { all.push({ eid: l.id, kind: 'rec', m: x }); });
    });
    all.forEach(function (it) {
      var m = it.m;
      if (!m.loc || m.loc.length < 2) return;
      var key = it.kind + m.name + m.loc.join(',');
      if (seen.has(key)) return;
      seen.add(key);
      if (it.kind === 'src') {
        var tag = m.virt ? '（境外示意）' : m.external ? '（六环外）' : '';
        var html = '<div class="srcmark" data-eid="' + escapeHtml(it.eid) + '">' +
          '<svg width="14" height="13" viewBox="0 0 14 13"><path d="M7 1 L13.5 12 L0.5 12 Z" fill="#16456B" stroke="#F7F7F5" stroke-width="1.2"/></svg>' +
          '<span class="srcmark-name">' + escapeHtml(m.name + tag) + '</span></div>';
        srcLayer.addLayer(L.marker(m.loc, {
          icon: L.divIcon({ className: 'srcmark-wrap', html: html, iconSize: [14, 13], iconAnchor: [7, 7] }),
          interactive: false, pane: 'markPane', keyboard: false
        }));
      } else {
        var html2 = '<div class="recmark-row"><div class="recmark" data-eid="' + escapeHtml(it.eid) + '"></div>' +
          '<span class="recmark-name" data-eid="' + escapeHtml(it.eid) + '">' + escapeHtml(m.name) + '</span></div>';
        recLayer.addLayer(L.marker(m.loc, {
          icon: L.divIcon({ className: 'recmark-wrap', html: html2, iconSize: [12, 12], iconAnchor: [6, 6] }),
          interactive: false, pane: 'markPane', keyboard: false
        }));
      }
    });
  }

  /* ---------- 选中 / 高亮 ---------- */
  function applySelection(selId, chainIds, snap) {
    currentSel = { id: selId, chain: chainIds, snap: snap };
    if (!data || !map) return;
    hlGroup.clearLayers();
    snapLayer.clearLayers();
    var chain = new Set(chainIds);
    var hasSel = !!selId;

    data.systems.forEach(function (s) {
      var on = chain.has(s.id);
      (baseLines[s.id] || []).forEach(function (pl) {
        pl.setStyle({ opacity: hasSel ? (on ? 0 : 0.15) : 0.92 });
      });
    });
    data.lakes.forEach(function (l) {
      var on = chain.has(l.id);
      (baseLakes[l.id] || []).forEach(function (pg) {
        pg.setStyle(hasSel
          ? { opacity: on ? 0 : 0.12, fillOpacity: on ? 0 : 0.1 }
          : { opacity: 0.9, fillOpacity: 0.75 });
      });
    });
    document.querySelectorAll('.srcmark, .recmark, .recmark-name').forEach(function (el) {
      var eid = el.dataset.eid;
      var on = eid && chain.has(eid);
      el.style.opacity = !hasSel ? '' : on ? '1' : '0.15';
      el.classList.toggle('hl', !!hasSel && !!on);
    });
    arrowLayer.eachLayer(function (ly) {
      var el = ly.getElement();
      if (el) el.style.opacity = hasSel ? '0.12' : '';
    });

    if (!hasSel) return;
    chainIds.forEach(function (id) {
      var s = sysById[id];
      if (s) {
        var cat = data.categories[s.cat] || { weight: 3 };
        s.paths.forEach(function (path) {
          L.polyline(path, { color: '#F7F7F5', weight: cat.weight + 5.5, opacity: 1, pane: 'hlPane', interactive: false, lineCap: 'butt' }).addTo(hlGroup);
          L.polyline(path, { color: HL, weight: cat.weight + 2, opacity: 1, pane: 'hlPane', interactive: false, lineCap: 'butt' }).addTo(hlGroup);
        });
        if (s.cat !== 'ext') {
          arrowsFor(orientedPaths(id), 2.6).forEach(function (a) {
            var html = '<svg width="18" height="18" viewBox="0 0 16 16" style="transform:rotate(' + a.angle + 'deg)">' +
              '<path d="M8 2 L13 13 L8 10 L3 13 Z" fill="' + HL + '" fill-opacity="1"/></svg>';
            L.marker(a.pt, {
              icon: L.divIcon({ className: 'flow-arrow', html: html, iconSize: [18, 18], iconAnchor: [9, 9] }),
              interactive: false, pane: 'hlPane', keyboard: false
            }).addTo(hlGroup);
          });
        }
      }
      var lk = lakeById[id];
      if (lk) {
        lk.polys.forEach(function (ring) {
          L.polygon(ring, {
            color: HL, weight: 2.5, opacity: 1, fillColor: HL, fillOpacity: 0.28,
            pane: 'hlPane', interactive: false
          }).addTo(hlGroup);
        });
      }
    });
    if (snap) {
      snapLayer.addLayer(L.marker(snap, {
        icon: L.divIcon({ className: 'snapdot-wrap', html: '<div class="snapdot"></div>', iconSize: [16, 16], iconAnchor: [8, 8] }),
        interactive: false, pane: 'snapPane', keyboard: false
      }));
    }
  }

  return {
    init: init,
    setData: setData,
    setPropertyData: setPropertyData,
    setResaleData: setResaleData,
    setMode: setMode,
    filterProperties: filterProperties,
    selectProperty: selectProperty,
    clearProperty: clearProperty,
    selectResale: selectResale,
    clearResale: clearResale,
    routeQuery: function () { return routeState().query; },
    routeSelected: function () { return routeState().selected; },
    routeMode: function () { return routeState().mode; },
    routePropertyQuery: function () { return routeState().propertyQuery; },
    routePropertySelected: function () { return routeState().propertySelected; },
    routeDistrict: function () { return routeState().district; },
    routeMinArea: function () { return routeState().minArea; },
    routeMaxTotal: function () { return routeState().maxTotal; },
    routeEvidence: function () { return routeState().evidence; },
    updateRoute: updateRoute,
    panelTransition: function (mode) {
      window.requestAnimationFrame(function () {
        var panel = document.querySelector('.side-body');
        if (panel) panel.scrollTo({ top: 0, behavior: 'auto' });
        window.requestAnimationFrame(function () {
          var target = null;
          if (mode === 'water-detail') target = document.getElementById('detail-title');
          if (mode === 'property-detail') target = document.getElementById('property-detail-title');
          if (mode === 'resale-detail') target = document.getElementById('resale-detail-title');
          if (mode === 'water-search') target = document.getElementById('water-search');
          if (mode === 'property-search') target = document.getElementById('property-search');
          if (target && mode.indexOf('detail') >= 0) target.focus({ preventScroll: true });
          if (target && mode.indexOf('search') >= 0) target.focus();
          if (map) map.invalidateSize({ pan: false });
        });
      });
    },
    select: function (selId, chainJson, snapLat, snapLng, hasSnap) {
      var chain;
      try { chain = JSON.parse(chainJson); } catch (e) { chain = []; }
      applySelection(selId, chain, hasSnap ? [snapLat, snapLng] : null);
    },
    clear: function () {
      currentSel = null;
      applySelection(null, [], null);
    },
    fit: function (minLat, minLng, maxLat, maxLng) {
      if (!map) return;
      var reduceMotion = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;
      map.flyToBounds(L.latLngBounds([minLat, minLng], [maxLat, maxLng]).pad(0.12), {
        maxZoom: 12,
        duration: reduceMotion ? 0 : 0.9,
        animate: !reduceMotion
      });
    }
  };
})();
