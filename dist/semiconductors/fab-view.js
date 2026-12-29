'use strict'
;(() => {
const data=window.CHIP_FABS
if(!data)return
const {cities,categories,states}=data
const colors=['#81caff','#59e8cd','#ffc56a','#ff9185','#dcb0ff']
const areas={cn:'全国',yrd:'长三角',prd:'珠三角'}
const sizes=[...new Set(cities.flatMap(c=>c.entries.flatMap(e=>e.sizes)))].sort((a,b)=>b-a)
// Label positions are in the same 800 × 560 frame as the basemaps.
// The leader always terminates at the administrative centre.
const labels={
 北京:[368,143],天津:[380,209],大连:[640,171],青岛:[645,226],济南:[388,266],
 西安:[277,288],成都:[210,345],重庆:[262,405],武汉:[398,346],长沙:[346,442],株洲:[342,502],
 晋江:[663,413],厦门:[633,462],长三角:[671,348],珠三角:[592,523],
 淮安:[460,62],合肥:[151,183],南京:[277,125],宜兴:[288,277],无锡:[557,163],上海:[664,242],
 杭州:[326,359],绍兴:[383,428],宁波:[661,385],丽水:[527,512],
 广州:[140,106],东莞:[538,117],深圳:[668,319],珠海:[224,445]
}
const E=s=>String(s).replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
const entries=list=>list.flatMap(c=>c.entries)
const diameter=e=>e.sizes.length?e.sizes.join('/')+'″':'—'
const match=(c,e,t)=>[c.name,e.name,e.product,e.category,diameter(e)].join(' ').toLowerCase().includes(t)
function route(state){
 const {area='cn',...params}=state
 const query=new URLSearchParams(Object.entries(params).filter(([,v])=>v)).toString()
 return '#fabs/'+area+(query?'?'+query:'')
}
function search(term){
 return cities.flatMap(c=>{
  const rows=c.entries.filter(e=>match(c,e,term))
  if(!rows.length)return []
  return ['<a href="'+E(route({area:c.view,city:c.code}))+'">'+E(c.name)+' · 晶圆厂地图<small>'+E(rows.slice(0,3).map(e=>e.name+' '+diameter(e)).join('、'))+(rows.length>3?' 等':'')+'</small></a>']
 }).slice(0,6)
}
function symbol(e,x,y){
 const color=colors[categories.indexOf(e.category)]
 const s=states.indexOf(e.status)
 if(s===1)return '<path d="M'+x+' '+(y-5)+'l5 5 -5 5 -5 -5Z" fill="'+color+'"/>'
 if(s===3)return '<path d="M'+(x-4)+' '+y+'h8" stroke="'+color+'" stroke-width="2"/>'
 return '<circle cx="'+x+'" cy="'+y+'" r="3.7" fill="'+(s===2?'none':color)+'" stroke="'+color+'" stroke-width="1.5"/>'
}
function marker(label,point,rows,href,selected,zone=false){
 const [x,y]=point,[tx,ty]=labels[label], count=rows.length
 const width=zone?123:Math.max(91,count*11+6)
 const toward=tx<x?1:-1
 const end=tx+toward*(width/2+4)
 const r=zone?23:4
 const detail=zone?'<text x="'+x+'" y="'+(y+6)+'" class="fab-bubble">'+count+'</text>':
  rows.map((e,i)=>symbol(e,tx+(i-(count-1)/2)*11,ty+14)).join('')
 const desc=label+'，'+count+' 条'+(zone?'，展开区域':'')
 return '<g class="fab-mark'+(zone?' zone':'')+(selected?' selected':'')+'">'+
 '<a href="'+E(href)+'" tabindex="-1" aria-hidden="true"><title>'+desc+'</title><path class="fab-line" d="M'+x+' '+y+'L'+(end+toward*15)+' '+ty+'H'+end+'"/>'+
 (zone?'<circle class="fab-orbit" cx="'+x+'" cy="'+y+'" r="32"/>':'')+
 '<circle class="fab-dot" cx="'+x+'" cy="'+y+'" r="'+r+'"/>'+(zone?detail:'')+'</a>'+
 '<a href="'+E(href)+'" aria-label="'+desc+'">'+
 '<rect class="fab-hit" x="'+(tx-width/2)+'" y="'+(ty-23)+'" width="'+width+'" height="47" rx="6"/>'+
 '<text x="'+tx+'" y="'+(ty+(zone?6:0))+'">'+label+(zone?'':'<tspan dx="7" class="fab-count">'+count+'</tspan>')+'</text>'+
 (zone?'<path class="fab-arrow" d="M'+(tx+40)+' '+(ty-6)+'l6 6 -6 6"/>':'')+(zone?'':detail)+'</a></g>'
}
function diagram(state,list,city){
 const area=state.area
 const marks=list.filter(c=>c.view===area).map(c=>marker(c.name,c.point,c.entries,route({...state,city:city===c?'':c.code}),city===c))
 if(area==='cn')for(const [key,p] of [['yrd',[539,338]],['prd',[475,464]]]){
  const rows=entries(list.filter(c=>c.view===key))
  if(rows.length)marks.push(marker(areas[key],p,rows,route({...state,area:key,city:''}),false,true))
 }
 return '<div class="fab-window"><svg class="fab-plot" viewBox="0 0 800 560" role="group" aria-label="'+areas[area]+'晶圆厂分布">'+
  '<image width="800" height="560" href="fab-'+area+'.svg"/>'+
  (area==='cn'?'<text class="fab-islands" x="69" y="527">南海诸岛</text>':'')+marks.join('')+'</svg></div>'
}
const select=(key,title,options,current)=>'<select data-fab="'+key+'" aria-label="'+title+'"><option value="">全部'+title+'</option>'+
 options.map(([v,t])=>'<option value="'+v+'"'+(current===String(v)?' selected':'')+'>'+E(t)+'</option>').join('')+'</select>'
const baseline=entries(cities)
const rowIndex=new Map(baseline.map((e,i)=>[e,i]))
const owner=cities.flatMap(c=>c.entries.map(()=>c))
const studyTabs={review:'逐厂核实',leads:'增补线索',traces:'检索记录'}
let loading=false
function loadStudy(refresh){
 if(loading||window.CHIP_FAB_RESEARCH!==undefined)return
 loading=true
 const script=document.createElement('script')
 script.src='fab-study.js?v='+data.study
 script.onload=script.onerror=()=>{
  window.CHIP_FAB_RESEARCH??=null
  if(location.hash.split('/')[0]==='#fabs')refresh()
 }
 document.head.append(script)
}
function studyNav(active,study){
 const tab=(key,name)=>'<a href="#fabs/'+key+'"'+(key===active?' class="active" aria-current="page"':'')+'>'+name+'</a>'
 const progress=study?new Set(study.facts.filter(f=>f.row>=0&&f.field!=='差异').map(f=>f.row)).size:0
 return '<div class="fab-tools fab-reading"><div class="tags">'+tab('cn','地图')+
  Object.entries(studyTabs).map(([key,name])=>tab(key,name)).join('')+'</div>'+
 (study?'<small>'+study.day+'　'+study.rounds+' 轮 · '+study.files+' 份材料 · '+progress+' / '+baseline.length+' 条有字段证据</small>':'')+'</div>'
}
function rowChecks(study,row){
 return study.checks.filter(c=>c.rows.includes(row)).map(c=>c.learning?
   {...c,pages:c.learning.hits[c.rows.indexOf(row)],failures:0}:c)
}
function readerTrace(c){
 const a=c.learning
 const x=a.experiment
 const host=x?.host,v=a.outcome?.host
 const arm=(name,s)=>'<p class="sub">'+name+'　'+s.indexed+' 条索引，取得 '+s.opened+' 份原件，送审 '+s.returned+' 页'+
   (s.jobs.length?'　'+s.jobs.map(E).join('、'):'')+'</p>'
 const comparison=host?'<p>研究宿主　'+E(v.decision)+' · 生效版本 '+E(v.active.slice(0,10))+'</p>'+
   (host.executed?'<p>候选版 '+E(v.candidate.slice(0,10))+' 独有 '+v.added.length+' 个字段，对照版独有 '+v.lost.length+' 个，两版共有 '+v.common.length+' 个。</p>':'')+
   arm('对照版',host.control)+(host.trial?arm('候选版',host.trial):''):''
 const strategy=x?'<p>'+(x.streak?'此前连续 '+x.streak+' 轮无独立新增。':'')+'拟试验　'+E(x.change)+'</p><p>'+E(x.goal)+'</p>'+
   (x.prior?'<p class="sub">前一版本　'+E(x.prior)+'</p>':'')+(x.files!=null?'<p>披露索引 '+x.indexed+' 条，选中 '+x.selected+' 份，取得 '+x.files+' 份原件。</p>':''):''
 const result=a.revision?'MoonBit '+E(a.revision)+' · '+a.passed+' 个样例通过':a.failed?(x?'研究方法未通过实测':'接口未通过实测'):a.route==='寻找新来源'?'':'未采用采集器'
 const gain=a.outcome
 const sites=(a.publishers||[]).map(p=>{
   const state=p.pages?p.pages+' 页送审 · 新增 '+p.fields+' 个字段':
     !p.reads?'未完成试读':p.failed===p.reads?'未能读取有效内容':'未选出新原文'
   const proof=p.via+(/\.pdf$/i.test(p.via)?'#page='+p.page:'')
   return '<p><a href="'+E(proof)+'" target="_blank" rel="noopener noreferrer" title="查看入口依据">'+E(p.host)+'</a>　'+
      (p.title&&p.title!==p.host?E(p.title)+'　':'')+E(p.formats.join(' / '))+'　'+state+
      (p.requests?.length?'　<a href="'+E(p.requests[0])+'" target="_blank" rel="noopener noreferrer">公开查询示例 ↗</a>':'')+'</p>'
 }).join('')
 const title=gain?E(a.route)+' · 首次补证 '+gain.newRows.length+' 条 · 新增 '+gain.newFields.length+' 个字段':
  c.rows.length+' 条待核 · '+c.pages+' 页送审 · '+a.answered.length+' 条新增证据'
 const target=a.expected?' / '+a.expected:''
 const fields=new Map()
 for(const [i,f] of gain?.newFields||[])fields.set(i,[...(fields.get(i)||[]),f])
 const evidence=(gain?[...fields.keys()]:a.answered).map(i=>'<a href="#fabs/review?row='+i+'">'+E(owner[i].name+' · '+baseline[i].name+(fields.has(i)?'　'+fields.get(i).join('、'):''))+'</a>').join('　')
 const compared=(a.compared||[]).map(([i,via])=>'<p>同期其他路径补证　<a href="#fabs/review?row='+i+'">'+E(owner[i].name+' · '+baseline[i].name)+'</a>　'+E(via)+'</p>').join('')
 const note=gain?'<p>'+c.rows.length+' 条待核，'+c.pages+' 页送审'+(a.archive?'，其中 '+a.archive+' 页来自存量文件':'')+'。扣除已有字段和同期其他路径的结果后，'+E(gain.verdict)+'。'+
   (gain.candidatePages?'<a href="#fabs/leads">另有 '+gain.candidatePages+' 页增补线索</a>。':'')+
   (gain.disputedRows?gain.disputedRows+' 条差异待核。':'')+'</p>'+compared:''
 const history=a.history.map((h,i)=>'<div class="fab-trace"><span>'+(i+1)+' · '+E(h.action)+'　'+(h.cause?E(h.cause):E(h.status))+(h.passed?' · '+h.passed+' 个样例通过':'')+'</span><span>'+
  (h.gain==null?'':'盲测净命中 '+h.gain+target)+'</span><span>'+(h.recovered==null?'':'模拟漏读净命中 '+h.recovered+target)+'</span></div>').join('')
 return '<details class="panel fab-brief"><summary>第 '+a.round+' 轮　'+title+(result?'　<small>'+result+'</small>':'')+'</summary>'+
  '<div class="inset">'+note+(evidence?'<p>'+evidence+'</p>':'')+comparison+(a.gap?'<p>'+E(a.gap)+'</p>':'')+strategy+'<p>已存 '+a.originals+' 份原件，'+a.hits.filter(Boolean).length+' 条有候选正文。'+
  (c.failures?c.failures+' 次读取失败。':'')+'</p>'+(!host&&a.search.length?'<p class="sub">'+a.search.map(E).join('　')+'</p>':'')+
  (sites?'<details><summary>发布机构与入口依据</summary>'+sites+'</details>':'')+'</div>'+history+'</details>'
}
function studyPage(scope,q,study){
 const title=studyTabs[scope]
 const header='<div class="title"><h1>晶圆厂地图 · '+title+'</h1></div>'+studyNav(scope,study)
 if(!study)return header+(study===undefined?'<p role="status">正在加载核实记录…</p>':'<p role="alert">核实记录未载入。请检查本地 fab-study.js 后刷新。</p>')
 const row=q.has('row')?Number(q.get('row')):-1
 const focus=scope==='review'&&baseline[row]
 const trace=scope==='traces'
 const columns=['厂址','产线','产能','工艺','进度']
 const options=trace?['有正文','无命中','读取不全',...(study.checks.some(c=>c.learning)?['研究改进']:[])]:[...columns,'差异',...(scope==='review'?['待补证']:[])]
 const field=trace&&q.get('field')==='采集器'?'研究改进':options.includes(q.get('field'))?q.get('field'):''
 const picked=q.get('city')||''
 const city=scope==='leads'&&cities.some(c=>c.name===picked)?picked:''
 const relevant=study.facts.filter(f=>scope==='review'?f.row>=0:f.row===-1&&(!city||f.city===city))
 const pending=baseline.map((_,i)=>i).filter(i=>!relevant.some(f=>f.row===i&&f.field!=='差异'))
 const count=t=>t==='待补证'?pending.length:new Set(relevant.filter(f=>!t||f.field===t).map(f=>f.row)).size
 const filter=focus?'':'<div class="tags fab-filter">'+['',...options].filter(t=>!t||trace||count(t)).map(t=>
   '<a href="#fabs/'+scope+'?field='+encodeURIComponent(t)+(city?'&amp;city='+encodeURIComponent(city):'')+'"'+(field===t?' class="active"':'')+'>'+(t||'全部')+(scope==='review'?'　'+count(t):'')+'</a>').join('')+
   (city?'<a href="#fabs/leads">查看全部城市</a>':'')+'</div>'
 if(trace){
   const items=study.checks.filter(c=>!field||(field==='研究改进'?c.learning:field==='有正文'?c.pages:field==='读取不全'?c.failures:!c.pages&&!c.failures))
   const readers=items.filter(c=>c.learning).reverse().map(readerTrace).join('')
   const rows=items.filter(c=>!c.learning).map(c=>'<div class="fab-trace"><span>'+E(c.via)+'</span><span>'+E(c.term)+'</span><small>'+(c.pages?c.pages+' 页命中':c.failures?'未读到正文':'无命中')+(c.failures?' · '+c.failures+' 次读取失败':'')+'</small></div>').join('')
   return header+filter+readers+(rows?'<div class="panel">'+rows+'</div>':readers?'':'<p class="panel inset">暂无此类检索记录。</p>')
 }
 if(field==='待补证'&&!focus){
   return header+filter+'<div class="panel">'+pending.map(i=>{
     const e=baseline[i],checks=rowChecks(study,i)
     const reason=checks.some(c=>c.pages)?'正文归属待核':checks.some(c=>c.failures)?'读取不全':'暂无命中'
     return '<a class="fab-trace" href="#fabs/review?row='+i+'"><strong>'+E(owner[i].name+' · '+e.name)+'</strong><span>'+E(e.product)+'　'+diameter(e)+'</span><small>'+reason+' ›</small></a>'
   }).join('')+'</div>'
 }
 if(focus&&!relevant.some(f=>f.row===row)){
   const p=owner[row],tries=rowChecks(study,row)
   return header+'<div class="panel inset"><h2>'+E(p.name+' · '+focus.name)+'　'+diameter(focus)+'</h2><p>尚无可归到这条记录的厂址、产线、产能、工艺或进度原文。</p>'+
   tries.map(c=>'<p class="sub">'+E(c.via)+' · '+E(c.term)+'　'+(c.pages?c.pages+' 页命中，归属待核':c.failures?'读取不全':'未命中')+'</p>').join('')+
   '<p><a href="'+E(route({area:p.view,city:p.code}))+'">返回'+p.name+'地图</a></p></div>'
 }
 const groups=new Map()
 for(const f of relevant){
   if(focus?f.row!==row:field&&f.field!==field)continue
   const key=f.row<0?(f.city||'城市待核')+' · '+f.site:f.row
   if(!groups.has(key))groups.set(key,[])
   groups.get(key).push(f)
 }
 const cards=[...groups].map(([id,facts])=>{
   const place=owner[id],e=baseline[id]
   const name=e?place.name+' · '+e.name+'　'+diameter(e):id
   const link=e?'<a href="'+E(route({area:place.view,city:place.code}))+'">返回'+place.name+'地图</a>':''
   const rows=new Map()
   const missing=columns.filter(col=>!study.facts.some(f=>f.row===id&&f.field===col))
   for(const f of facts.sort((a,b)=>b.source.date.localeCompare(a.source.date))){
     const s=f.source, key=JSON.stringify([s.url,s.page,s.text])
     if(facts.some(t=>t.field===f.field&&t.scope===f.scope&&t.source.url===s.url&&t.source.page===s.page&&t.source.text.length>s.text.length&&t.source.text.includes(s.text)))continue
     if(!rows.has(key))rows.set(key,{s,fields:new Set(),scopes:new Set(),via:f.via})
     const item=rows.get(key)
     item.fields.add(f.field)
     if(f.scope!=='其他')item.scopes.add(f.scope)
   }
   const detail=[...rows.values()].map(({s,fields,scopes,via})=>{
     const pdf=!s.kind||(s.kind!=='发布机构原文'&&/\.pdf($|\?)/i.test(s.url))
     const href=s.url+(pdf?'#page='+s.page:'')
     return '<div class="fab-quote"><div><strong>'+E([...fields].join(' · '))+'</strong>　<small>'+E([...scopes].join(' · '))+'</small></div><div><p>'+E(s.text)+'</p>'+
     '<small>'+E(s.date)+'　'+E(s.issuer)+'　<a target="_blank" rel="noreferrer" href="'+E(href)+'">'+E(s.title)+(pdf?' · 第 '+s.page+' 页':'')+' ↗</a></small>'+(via&&/^(追读|上游|下游|供需反查|已读文档)/.test(via)?'<small class="fab-via">'+E(via)+'</small>':'')+'</div></div>'
   }).join('')
   const note=e?'原图　'+e.product+' · '+e.status:[...new Set(facts.map(f=>f.source.issuer))].join('、')+' · '+[...new Set(facts.map(f=>f.field))].join('、')
   const caption='<strong>'+E(name)+'</strong>　<small>'+E(note)+'</small>'+(e?'<small class="fab-fields">'+E([...new Set(facts.map(f=>f.field))].join(' · '))+'</small>':'')
   const gap=e&&missing.length?'<small class="fab-via">待补　'+missing.join('、')+'</small>':''
   if(focus)return '<section class="panel"><div class="head"><h2>'+E(name)+'</h2><a href="../index.html#row='+id+'">变迁记录</a>'+link+'</div><div class="inset">'+E(note)+gap+'</div>'+detail+'</section>'
   return '<details class="panel fab-brief"><summary>'+caption+'</summary>'+detail+(link?'<div class="inset">'+link+gap+'</div>':'')+'</details>'
 }).join('')
 const note=scope==='leads'?'按原文名称列出候选厂区、分期和新线。不同名称可能指向同一厂区，尚未并入原图。':'数字按原图条目统计，同一条可命中多个字段。项目选址和规划产能不代表已经投产。'
 return header+(focus?'<a href="#fabs/review">查看全部核实记录</a>':'<p class="sub">'+note+'</p>')+filter+
  (cards||'<p class="inset">尚未取得相符原文。</p>')
}
function view(id='',index){
 const [scope,params]=id.split('?')
 const study=window.CHIP_FAB_RESEARCH
 if(Object.hasOwn(studyTabs,scope))return studyPage(scope,new URLSearchParams(params),study)
 const area=Object.hasOwn(areas,scope)?scope:'cn'
 const q=new URLSearchParams(params),valid=(key,values)=>values.includes(q.get(key))?q.get(key):''
 const cat=valid('type',categories.map((_,i)=>String(i))), size=valid('size',sizes.map(String))
 const status=valid('status',states.map((_,i)=>String(i)))
 const base=cities.filter(c=>area==='cn'||c.view===area)
 const filtered=base.map(c=>({...c,entries:c.entries.filter(e=>(cat===''||e.category===categories[cat])&&(!size||e.sizes.includes(+size))&&(status===''||e.status===states[status]))}))
 const list=filtered.filter(c=>c.entries.length)
 const city=filtered.find(c=>c.view===area&&String(c.code)===q.get('city'))
 const state={area,type:cat,size,status,city:city?.code||''}, selected=city?[city]:list
 const local=(patch,content,cls='',active=false)=>'<a href="'+E(route({...state,...patch}))+'" class="'+cls+(active?' active':'')+'"'+(active?' aria-current="true"':'')+'>'+content+'</a>'
 const tabs=Object.entries(areas).map(([key,title])=>local({area:key,city:''},title,'',area===key)).join('')
 const legend=categories.map((name,i)=>local({type:cat===String(i)?'':String(i)},'<i style="background:'+colors[i]+'"></i>'+name,'fab-legend',cat===String(i))).join('')
 const controls=select('size','尺寸',sizes.map(s=>[s,s+' 英寸']),size)+select('status','状态',states.map((s,i)=>[i,s]),status)
 const count=entries(selected).length
 const header='<div class="title"><h1>'+data.title+'</h1><small>'+data.year+' 年图示样本　·　'+cities.length+' 城市　/　'+entries(cities).length+' 条记录</small></div>'
 const toolbar='<div class="fab-tools"><div class="tags">'+tabs+'</div><div class="row">'+controls+
 (cat!==''||size||status!==''||city?local({type:'',size:'',status:'',city:''},'重置','fab-clear'):'')+'</div></div>'
 const map='<div class="fab-map"><div class="fab-colors">'+legend+'</div>'+diagram(state,list,city)+
 '<div class="fab-key">'+states.map((s,i)=>'<span><svg width="14" height="14" aria-hidden="true">'+symbol({category:categories[0],status:s},7,7)+'</svg>'+(i===1?'新厂（2023 年起通线或投产）':i===3?'仅业务方向':s)+'</span>').join('')+'</div></div>'
 function item(e){
  const entity=index.find(n=>n.name===e.name)
  const title=entity?'<a href="#org/'+E(entity.id)+'" title="查看'+E(e.name)+'的企业关系">'+E(e.name)+'</a>':E(e.name)
  const row=rowIndex.get(e),facts=study?.facts.filter(f=>f.row===row)||[]
  const tags=[...new Set(facts.map(f=>f.field))]
  const record=tags.length?'<a class="fab-proof" href="#fabs/review?row='+row+'">'+E(tags.join(' · '))+' ›</a>':(study&&city?'<a class="fab-proof" href="#fabs/review?row='+row+'">待核 ›</a>':'')
  return '<div class="fab-entry"><div><strong>'+title+'</strong><small>'+E(e.product)+'</small>'+record+'</div><span>'+diameter(e)+'</span><small>'+E(e.status)+'</small></div>'
 }
 const rows=selected.filter(c=>c.entries.length).map(c=>{
  const heading=city?'':'<h3>'+local({area:c.view,city:c.code},c.name+'<small>'+c.entries.length+' 条</small>')+'</h3>'
  return '<section>'+heading+c.entries.map(item).join('')+'</section>'
 }).join('')
 const summary='<div class="fab-summary"><h2>'+(city?city.name:areas[area])+' · '+count+' 条</h2>'+
 (city?local({city:''},'查看'+areas[area]):list.length?select('city','城市',list.map(c=>[c.code,c.name]),''):'')+'</div>'
 const more=city&&study?.facts.some(f=>f.row===-1&&f.city===city.name)?'<a class="inset" href="#fabs/leads?city='+encodeURIComponent(city.name)+'">查看'+city.name+'增补线索 ›</a>':''
 const details='<div class="fab-side"'+(city?' data-city="'+city.code+'"':'')+'>'+summary+more+'<div class="fab-rows" tabindex="0" aria-label="晶圆厂清单">'+(rows||'<p class="inset">没有符合条件的记录。'+local({type:'',status:'',size:'',city:''},'清除筛选')+'</p>')+'</div></div>'
 return header+studyNav('cn',study)+toolbar+'<section id="fab-atlas" class="panel" data-route="'+E(route(state))+'">'+map+details+'</section>'+
 '<div class="fab-source sub"><span>仅列部分工厂，按原图逐条收录。点位为城市中心，厂况待核。</span><span><a href="fab-atlas-2026.png" target="_blank" rel="noreferrer">'+data.source+' 原图</a>　<a href="https://datav.aliyun.com/portal/school/atlas/area_selector" target="_blank" rel="noreferrer">边界数据</a></span></div>'
}
document.addEventListener('change',event=>{
 const control=event.target, key=control.dataset.fab
 if(!key)return
 const [area,query]=document.getElementById('fab-atlas').dataset.route.slice(6).split('?')
 const state={area,...Object.fromEntries(new URLSearchParams(query)),[key]:control.value}
 if(state.city)state.area=cities.find(c=>String(c.code)===state.city).view
 location.hash=route(state)
})
window.FabAtlas={view,search,loadStudy}
})()
