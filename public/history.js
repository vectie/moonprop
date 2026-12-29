// Read-only browser projection. Bookmarkable filters, local watch list.
(() => {
  'use strict'
  const el = id => document.getElementById(id)
  const data = window.MOONPROP_HISTORY
  if (!data?.events || !data.items) {
    el('message').textContent = '本地记录未加载。请检查 history-data.js 后刷新页面。'
    return
  }
  const escape = s => String(s ?? '').replaceAll('&', '&amp;').replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;').replaceAll('"', '&quot;').replaceAll("'", '&#39;')
  const unique = list => [...new Set(list)]
  const materials = new Map(data.items.map(m => [m.id, m]))
  const evidence = x => x.refs ? x.refs.map(id => materials.get(id)) : [x]
  const name = x => x.topic || x.subject
  const text = x => x.title || x.text
  const sourceKey = s => [s.issuer, s.title, s.text].join(' ')
  const haystack = new Map()
  for (const item of [...data.items, ...data.events]) {
    const terms = [name(item), item.id, text(item), item.note, item.period]
    for (const m of evidence(item)) terms.push(m.subject, m.city, m.label, m.text, ...m.sources.map(sourceKey))
    haystack.set(item, terms.join(' ').toLowerCase())
  }
  const watchKey = 'moonprop.chronicle.watch.v2'
  let watched = new Map()
  const watchName = x => (x.refs ? 'event:' : 'item:') + name(x)
  const fresh = x => watched.has(watchName(x)) && !watched.get(watchName(x)).includes(x.id)
  try {
    watched = new Map(JSON.parse(localStorage.getItem(watchKey) || '[]').filter(([,ids]) => Array.isArray(ids)))
  } catch { /* Session-only mode. */ }
  const narrow = matchMedia('(max-width: 800px)')
  const link = params => '#' + new URLSearchParams(Object.entries(params).filter(([, v]) => v !== '' && v != null))
  const params = () => Object.fromEntries(new URLSearchParams(location.hash.slice(1)))
  const filters = ['q', 'from', 'to', 'layer', 'kind', 'clock']
  const day = x => x || '披露日未知'
  const dateLabel = (raw, clock) => clock === 'year' ? '发生' : clock === 'date' ? '披露' : raw ? '收录' : '记录'
  const kindClass = x => ({'进展':'done','计划':'extra','补证':'evidenced','更正':'changed','撤回':'changed'})[x.kind] || ''
  const badge = x => x.kind ? '<span class="kind '+kindClass(x)+'">'+escape(x.kind)+'</span>' : ''
  const choices = (id, options, current) => {
    el(id).innerHTML = options.map(([v, label]) =>
      '<option value="'+escape(v)+'">'+escape(label)+'</option>').join('')
    el(id).value = options.some(([v]) => v === current) ? current : ''
  }
  let state
  // Compare only a dated statement on the same atlas row, site and field.
  // Different wording can be a new claim or just a paraphrase.
  function compareReadings(items) {
    const groups = new Map(), result = new Map()
    for (const m of items) {
      if (m.row < 0 || !m.date) continue
      const key = JSON.stringify([m.row, m.subject, m.label.split(' · ')[0]])
      if (!groups.has(key)) groups.set(key, [])
      groups.get(key).push(m)
    }
    for (const group of groups.values()) {
      group.sort((a,b) => a.date.localeCompare(b.date))
      let latest = [], today = []
      const quotes = new Map()
      for (const m of group) {
        if (today.length && today[0].date !== m.date) {
          latest = today
          for (const item of latest) quotes.set(item.text, item)
          today = []
        }
        const copy = quotes.get(m.text)
        if (latest.length) result.set(m, {prior:copy ? [copy] : latest, repeated:!!copy})
        today.push(m)
      }
    }
    return result
  }

  function selectView(p) {
    const raw = p.view === 'items'
    const clock = p.clock === 'logged' ? raw ? 'seen' : 'logged' : p.clock === 'year' ? 'year' : 'date'
    const date = x => x[clock]
    // Limit context (including supersession) before applying any display filter.
    const asOf = x => !p.to || (date(x) && date(x) <= p.to)
    // Occurrence years are a retrospective, distinct from the as-of views.
    const superseded = new Set(data.events.map(e => e.replaces))
    const all = raw ? data.items : clock === 'year' ?
      data.events.filter(e => e.year && !superseded.has(e.id)) : data.events
    const visible = all.filter(asOf)
    const compared = compareReadings(raw ? visible : [])
    const revised = new Map(visible.filter(e => e.replaces).map(e => [e.replaces, e]))
    const checked = new Map(visible.filter(e => e.checks && !revised.has(e.id)).map(e => [e.checks, e]))
    const related = x => evidence(x).some(m => String(m.row) === p.row)
    const words = (p.q || '').toLowerCase().trim().split(/\s+/)
    const byKind = x => {
      if (!p.kind) return true
      if (raw && p.kind === 'undated') return !x.date
      if (raw) return p.kind === 'repeat' ? compared.get(x)?.repeated : compared.has(x)
      return p.kind === 'pending' ? x.kind === '计划' && !checked.has(x.id) && !revised.has(x.id) : x.kind === p.kind
    }
    const matches = x => (!p.row || related(x)) && (!p.watch || watched.has(watchName(x))) &&
      words.every(s => haystack.get(x).includes(s)) && (!p.layer || x.layer === p.layer) &&
      byKind(x)
    const order = (a,b) => date(b).localeCompare(date(a)) || b.date.localeCompare(a.date)
    const matched = visible.filter(matches)
    const rows = matched.filter(x => (!p.from || date(x) >= p.from) && (!p.year || x.year === p.year)).reverse().sort(order)
    const selected = rows.find(x => x.id === p.id) || rows[0]
    return {p, raw, clock, date, visible, revised, checked, rows, order, selected, matched, compared}
  }

  function drawScale() {
    const {raw, clock, p, date, rows, matched} = state
    const label = dateLabel(raw, clock)
    el('heading').textContent = raw ? '半导体研究材料' : '半导体产业变迁'
    el('amount').textContent = rows.length + (raw ? ' 条材料' : ' 条记录')
    el('stamp').textContent = p.to ? '截至 ' + p.to : '更新至 ' + data.last
    el('clock').options[1].textContent = raw ? '按收录日' : '按记录日'
    el('download').disabled = !rows.length
    el('watch').setAttribute('aria-pressed', String(!!p.watch))
    const pending = rows.filter(fresh).length
    el('watch').textContent = '只看关注'+(pending?' · '+pending+' 条新记录':'')
    el('reset').disabled = !['q','from','to','kind','row','layer','watch','clock'].some(k => p[k])
    const site = p.row && state.visible.flatMap(evidence).find(m => String(m.row) === p.row)
    el('focusRow').innerHTML = !p.row ? '' : '<button data-clear-row>'+escape(site?.subject.split(' · ')[0] || '未知厂区')+' · 取消限定</button>'
    el('status').textContent = p.from && p.to && p.from > p.to ? '起始日期晚于截止日期，请调整时间范围。' :
      p.id && state.selected?.id !== p.id ? '这条记录不在当前范围，已显示符合条件的结果。' : ''
    // Keep earlier bins for context. Never count beyond the disclosure horizon.
    const bins = new Map()
    for (const item of matched) {
      const key = clock === 'date' ? date(item).slice(0,4) : date(item)
      if (key) bins.set(key, (bins.get(key) || 0) + 1)
    }
    const max = Math.max(...bins.values())
    el('years').innerHTML = [...bins].sort(([a],[b]) => a.localeCompare(b)).map(([key,count]) => {
      const from = key.length === 4 ? key+'-01-01' : key
      const end = key.length === 4 ? key+'-12-31' : key
      const to = p.to && end > p.to ? p.to : end
      const current = clock === 'year' ? key === p.year : p.from === from && p.to === to
      const active = clock === 'year' ? !p.year || current : (!p.from || p.from <= to) && (!p.to || p.to >= from)
      const desc = key+' '+label+' '+count+' 条'
      return '<button class="bin'+(active?' active':'')+'" aria-label="'+desc+'" title="'+desc+
        '" aria-pressed="'+current+'" data-from="'+from+'" data-to="'+to+'"><b>'+count+'</b><i style="height:'+
        Math.ceil(29*count/max)+'px"></i><span>'+key+'</span></button>'
    }).join('')
    const unknown = matched.filter(x => !date(x)).length
    el('years').setAttribute('aria-label', label+'分布')
    if (unknown) el('years').insertAdjacentHTML('afterbegin','<span class="unknown">'+unknown+' 条无披露日</span>')
    const scale = el('years')
    const current = scale.querySelector('[aria-pressed=true]')
    scale.scrollLeft = current ? current.offsetLeft - (scale.clientWidth-current.offsetWidth)/2 : scale.scrollWidth
  }

  const sourceLinks = x => evidence(x).map(m => {
    const quotes = m.sources.map(s => {
      const pdf = /\.pdf(?:\?|$)/i.test(s.url) && Number.isInteger(s.page) && s.page > 0
      const url = s.url + (pdf ? '#page=' + s.page : '')
      return '<div class="quote"><blockquote>'+escape(s.text)+'</blockquote><p>'+escape(s.issuer)+' · '+day(s.date)+
        '　<a href="'+escape(url)+'" target="_blank" rel="noreferrer">'+escape(s.title)+
        (pdf ? ' · 第 '+s.page+' 页' : '')+'</a></p></div>'
    }).join('')
    return quotes+'<div class="origin">'+(x.refs ? '<a href="'+link({view:'items',id:m.id,clock:state.p.clock,to:state.p.to})+'">查看材料 '+escape(m.id)+'</a>' :
      '材料 '+escape(m.id))+(state.clock === 'date' && state.p.to ? '' : '<span>'+m.seen+' 收录</span>')+'</div>'
  }).join('')

  const followLink = e => state.rows.includes(e) ? link({...state.p,id:e.id}) :
    link({id:e.id, clock:state.p.clock, to:state.p.to, view:state.p.view})
  function timeline(x) {
    const {raw, clock, date, visible, order, p, revised, checked} = state
    if (raw) {
      const comparison = state.compared.get(x)
      const earlier = comparison ? '<section class="trail"><h3>'+
        (comparison.repeated?'相同表述曾经出现':'同一字段的前次披露')+'</h3>'+
        comparison.prior.map(m => '<p><a href="'+followLink(m)+'">'+day(m.date)+' · '+
          escape(m.sources[0].issuer)+'</a>　'+escape(m.text)+'</p>').join('')+'</section>' : ''
      const citations = data.events.filter(e => e.refs.includes(x.id) &&
        (!p.to || ((clock === 'date' ? e.date : e.logged) || '9999') <= p.to))
      return (x.gap ? '<p class="gap">'+escape(x.gap)+'</p>' : '') + citations.map(e =>
        '<p><a href="'+link({id:e.id,clock:p.clock,to:p.to})+'">相关记录 · '+escape(e.title)+'</a></p>').join('')+earlier
    }
    const rows = visible.filter(e => e.topic === x.topic).reverse().sort(order).reverse()
    const relation = (id, label) => {
      const other = visible.find(e => e.id === id)
      return other ? '<p class="relation">'+label+'　<a href="'+followLink(other)+'">'+escape(other.title)+'</a></p>' : ''
    }
    const pointers = relation(x.checks,'此前计划') + relation(checked.get(x.id)?.id,'后续进展') +
      relation(revised.get(x.id)?.id,revised.get(x.id)?.kind === '计划' ? '后续计划' : '已被'+(revised.get(x.id)?.kind || '')) + relation(x.replaces,'原记录')
    const full = clock === 'year' ? '<p><a href="'+link({id:x.id})+'">查阅这个项目的披露沿革</a></p>' : ''
    if (rows.length < 2) return pointers+full
    const before = p.from && rows.filter(e => date(e) && date(e) < p.from &&
      e.kind === '进展' && (!revised.has(e.id) || date(revised.get(e.id)) >= p.from)).at(-1)
    return pointers+'<section class="trail"><h3>项目沿革'+(p.to?' · 截至 '+escape(p.to):'')+'</h3>'+
      rows.map(e => '<a href="'+followLink(e)+'"'+(e === x?' aria-current="step"':'')+'><time>'+
      day(date(e))+'</time>'+badge(e)+'<span>'+(e === before?'<em>期初</em>':'')+
      (revised.has(e.id)?'<s>'+escape(e.title)+'</s>':escape(e.title))+'</span></a>').join('')+full+'</section>'
  }

  function drawDetail() {
    const {selected:x, raw, p} = state
    const detail = el('detail')
    const open = x && (!narrow.matches || p.id === x.id)
    detail.hidden = !open
    el('feed').hidden = narrow.matches && !!open
    if (!open) return
    const row = evidence(x).find(m => m.row >= 0)?.row
    const local = unique(evidence(x).map(m => m.city).filter(Boolean)).join('、')
    const watching = watched.has(watchName(x))
    const info = raw ? [x.label,day(x.date)+(x.date?' 披露':''),x.seen+' 收录'] :
      [x.layer,x.period,day(x.date)+(x.date?' 披露':''),x.logged+' 记录']
    if (p.to && state.clock === 'date') info.pop()
    const place = row == null ? escape(local) : '<a href="semiconductors/index.html#fabs/review?row='+row+
      '">'+escape(local)+' · 厂区资料</a>'
    detail.innerHTML = '<a class="back" href="'+link({...p,id:''})+'">返回列表</a>'+
      '<div class="subject"><h2>'+escape(name(x))+'</h2>'+
      (fresh(x)?'<button id="ack">标为已读</button>':'')+'<button id="follow" aria-pressed="'+watching+'">'+
      (watching?'已关注':'关注')+'</button></div><div class="meta">'+place+
      info.map(t => '<span>'+escape(t)+'</span>').join('')+'</div>'+
      (raw ? (x.text === x.sources[0].text && !state.compared.has(x) ? '' : '<p class="summary">'+escape(x.text)+'</p>') :
        '<h3 class="lead">'+badge(x)+escape(x.title)+'</h3><p class="summary">'+escape(x.note)+'</p>')+
      timeline(x)+(raw && state.compared.has(x) ? '<details class="evidence"><summary>来源原文</summary>'+sourceLinks(x)+'</details>' :
        '<section class="evidence"><h3>来源原文</h3>'+sourceLinks(x)+'</section>')
    function saveWatch(unfollow) {
      let saved = true
      try { localStorage.setItem(watchKey,JSON.stringify([...watched])) } catch { saved = false }
      render({...p, id:p.watch && unfollow ? '' : p.id},true)
      if (!saved) el('status').textContent = '浏览器未允许保存，关注只在本次打开有效。'
      if (!detail.hidden) el('follow').focus({preventScroll:true})
    }
    const key = watchName(x)
    el('follow').onclick = () => {
      if (watching) watched.delete(key)
      else watched.set(key, state.visible.filter(m => watchName(m) === key).map(m => m.id))
      saveWatch(watching)
    }
    if (fresh(x)) el('ack').onclick = () => {
      watched.get(key).push(x.id)
      saveWatch(false)
    }
  }

  function drawFeed() {
    const {raw, rows, p, selected, date, revised, compared} = state
    const feed = el('feed')
    if (!rows.length) {
      feed.innerHTML = '<div class="empty"><h2>'+(p.watch && !watched.size ? '还没有关注的项目' :
        '没有符合条件的'+(raw?'材料':'记录'))+'</h2>'+(p.row && !raw ?
        '<a href="'+link({view:'items',row:p.row,to:p.to,clock:p.clock})+'">查阅该厂区的原始材料</a>' :
        '<button data-reset>查看全部</button>')+'</div>'
      return
    }
    const start = Math.max(40, rows.indexOf(selected)+1)
    const chunk = start => rows.slice(0,start).map(x =>
      '<a class="entry" href="'+link({...p,id:x.id})+'"'+(x === selected?' aria-current="true"':'')+'>'+
      '<time>'+day(date(x))+'</time><div><div class="by">'+escape(name(x))+badge(x)+
      (fresh(x)?'<span class="fresh">新</span>':'')+
      (compared.has(x)?'<span class="kind">'+(compared.get(x).repeated?'同文再披露':'可对照')+'</span>':'')+
      (revised.has(x.id)?'<span>已'+(revised.get(x.id).kind === '计划' ? '更新' : revised.get(x.id).kind)+'</span>':'')+'</div>'+
      '<strong>'+escape(text(x))+'</strong></div></a>').join('') +
      (rows.length > start ? '<button class="more" data-more="'+start+'">再看 '+Math.min(rows.length-start,40)+' 条</button>' : '')
    feed.innerHTML = chunk(start)
    feed.onclick = ev => {
      const more = ev.target.closest('[data-more]')
      if (more) feed.innerHTML = chunk(Number(more.dataset.more)+40)
      if (ev.target.closest('[data-reset]')) reset()
    }
    const current = feed.querySelector('[aria-current]')
    if (current && !narrow.matches) {
      if (current.offsetTop < feed.scrollTop) feed.scrollTop = current.offsetTop
      else if (current.offsetTop+current.offsetHeight > feed.scrollTop+feed.clientHeight)
        feed.scrollTop = current.offsetTop+current.offsetHeight-feed.clientHeight
    }
  }

  function render(p, replace=false) {
    const raw = p.view === 'items'
    const was = state
    if (raw && p.clock === 'year') delete p.clock
    const byYear = p.clock === 'year'
    if (byYear) {
      delete p.from
      delete p.to
      delete p.kind
    } else delete p.year
    el('yearHint').hidden = !byYear
    el('dates').hidden = byYear
    el('clock').options[2].hidden = raw
    const options = p.to ? data.events.filter(e => {
      const d = p.clock === 'logged' ? e.logged : e.date
      return d && d <= p.to
    }) : data.events
    choices('layer',[['','全部层次'],...unique(options.map(e => e.layer)).map(v=>[v,v])],p.layer)
    choices('kind',raw ? [['','全部材料'],['compare','可对照'],['repeat','同文再披露'],['undated','披露日未知']] :
      [['','全部类型'],...unique(options.map(e => e.kind)).map(v=>[v,v]),
      ['pending','待跟进计划']],p.kind)
    for (const id of ['layer','kind']) {
      el(id).hidden = raw && id === 'layer' || byYear && id === 'kind'
      if (el(id).hidden || !el(id).value) delete p[id]
    }
    for (const id of ['from','to','q']) {
      if (el(id).value !== (p[id] || '')) el(id).value = p[id] || ''
      if (!el(id).value) delete p[id]
    }
    el('clock').value = byYear ? 'year' : p.clock === 'logged' ? 'logged' : 'date'
    if (replace) history.replaceState(null,'',link(p))
    state = selectView(p)
    const tab = raw ? 'items' : 'events'
    for (const k of ['items','events']) {
      const a = el(k)
      if (k === tab) a.setAttribute('aria-current','page')
      else a.removeAttribute('aria-current')
      a.href = link({view:k === 'items'?'items':'',q:p.q,row:p.row,from:p.from,to:p.to,clock:p.clock})
    }
    drawScale()
    drawDetail()
    drawFeed()
    if (!replace && p.id && !el('detail').hidden && (narrow.matches || was))
      el('detail').focus({preventScroll:true})
    if (!narrow.matches && p.id && el('detail').getBoundingClientRect().top < 0)
      el('detail').scrollIntoView({block:'start'})
    if (narrow.matches && !replace && (was?.p.id || p.id)) {
      const target = el('detail').hidden ? el('feed') : el('detail')
      target.scrollIntoView({block:'start'})
    }
  }
  function reset() { render({view:state.p.view},true) }
  function change(patch) { render({...state.p,...patch,id:''},true) }
  el('reset').onclick = reset
  el('focusRow').onclick = () => change({row:''})
  el('watch').onclick = () => change({watch:state.p.watch?'':'1'})
  el('years').onclick = ev => {
    const b = ev.target.closest('button')
    if (b && state.clock === 'year') return change({year:b.getAttribute('aria-pressed') === 'true' ? '' : b.dataset.from.slice(0,4)})
    if (b) change(b.getAttribute('aria-pressed') === 'true' ? {from:'',to:''} : {...b.dataset})
  }
  for (const id of filters) {
    el(id).addEventListener(id === 'q'?'input':'change', () =>
      change(id === 'clock' ? {clock:el(id).value === 'date'?'':'logged',from:'',to:''} : {[id]:el(id).value}))
  }
  el('download').onclick = () => {
    const {rows, raw, revised} = state
    const hideLog = state.p.to && state.clock === 'date'
    const csv = [['编号','主体','类型','内容','发生或目标时间','发生年','披露日','材料收录日','记录日','说明','关联计划','修订对象','后续修订','材料编号','出处','页码','原文']]
    for (const x of rows) for (const m of evidence(x)) for (const s of m.sources)
      csv.push([x.id,name(x),x.kind || x.label,text(x),x.period,x.year,s.date,hideLog?'':m.seen,hideLog?'':x.logged,x.note || x.gap,
        x.checks,x.replaces,revised.get(x.id)?.id,m.id,s.url,s.page,s.text])
    const cell = v => '"'+String(v ?? '').replace(/^\s*[=+\-@]/,"'$&").replaceAll('"','""')+'"'
    const url = URL.createObjectURL(new Blob(['\uFEFF',csv.map(r => r.map(cell).join(',')).join('\r\n')],{type:'text/csv;charset=utf-8'}))
    const a = document.createElement('a')
    a.href = url
    a.download = (raw?'半导体研究材料':'半导体产业变迁')+'-'+(state.p.to || data.last)+'.csv'
    a.click()
    setTimeout(() => URL.revokeObjectURL(url),1000)
  }
  addEventListener('hashchange', () => render(params()))
  narrow.addEventListener('change', () => render(params()))
  el('journal').hidden = false
  render(params())
  el('message').hidden = true
})()
