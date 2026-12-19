'use strict'
;(() => {
const {nodes,edges:baseline,regions,lanes,roles,counts,stats:S,notes,sources,profileURL}=window.CHIP_ATLAS
const by=id=>document.getElementById(id)
const E=s=>String(s??'').replaceAll('&','&amp;').replaceAll('<','&lt;').replaceAll('>','&gt;').replaceAll('"','&quot;')
const url=(href,text)=>'<a target="_blank" rel="noreferrer" href="'+E(href)+'">'+E(text)+' ↗</a>'
const name=id=>E(nodes[id].name)
const link=id=>'<a href="#org/'+id+'">'+name(id)+'</a>'
const chip=ids=>'<div class="tags">'+ids.map(link).join('')+'</div>'
const heading=(title,note)=>'<div class="title"><h1>'+title+'</h1><small>'+note+'</small></div>'
const subjects=Object.values(nodes)
const journal=window.CHIP_RESEARCH
const edges=baseline.concat(journal?.reviewed||[])
const studies=(journal?.notes||[]).slice().reverse()
const trails=journal?.trails||[]
const mentioned=new Map(trails.filter(t=>!Object.hasOwn(nodes,t.b)).map(t=>[t.b,t.name]))
const trailFor=n=>trails.find(t=>t.a===n.a&&t.b===n.b&&t.wave<n.wave)
const subjectLink=id=>mentioned.has(id)?'<a href="#research/org-'+E(id)+'">'+E(mentioned.get(id))+'</a>':link(id)
const layers=['产品','工厂','协作','技术演化']
const mentions=(n,id)=>n.a===id||n.b===id||n.evidence.some(s=>s.code===id)||n.lead===(mentioned.get(id)||nodes[id]?.name)
const part=name=>subjects.find(n=>n.name===name)
const kinds=['环评','招投标','产品目录','客户认证','专利','论文']
const excluded=new Set(journal?.excluded||[])
const medium=k=>k==='论文'?'论文元数据':k
const typeName=d=>d.kind==='专利'?d.url.endsWith('.pdf')?'专利公开文本':'专利报道':medium(d.kind)
const original=(u,p)=>p&&/\.pdf($|\?)/i.test(u)?u+'#page='+p:u
const stamp=s=>[s.issuer,s.kind&&!['专利','论文'].includes(s.kind)?s.kind:'',s.date,/\.pdf($|\?)/i.test(s.url)?'第 '+s.page+' 页':''].filter(Boolean).map(E).join(' · ')
const product=journal?.product
const stages=['材料','设备','工厂','工艺','验证','下游应用']
const productTitle=()=>E(product.selection.model)+' · '+E(product.selection.product)
const productLink=()=>product?'<a href="#product">单品追查　'+E(product.selection.model)+'</a>':''
const quotes=items=>items.map(s=>'<div class="evidence"><small>'+stamp(s)+'</small>'+url(original(s.url,s.page),s.title)+'<p class="excerpt">'+E(s.text)+'</p></div>').join('')
const targetName=id=>nodes[id]?.name||product?.steps.flatMap(t=>t.evidence).find(s=>s.code===id)?.issuer||id
const trackedRead=c=>['项目查证','站内查证','自编采集','跨站查证','原件追读','页眉识别'].includes(c.query.form)
function readerHistory(c){
 if(!['项目查证','站内查证','自编采集'].includes(c.query.form)||(c.details?.strategy==='literal'&&!c.details.inspection))return ''
 const {collector:r,history=[],error,task,inspection}=c.details||{}
 const attempts=history.map(row=>{
  const probe=row.recovered!=null?'，漏读复测净命中 '+row.recovered+' / '+task.expected:''
  const count=c.query.form==='项目查证'?probe+(row.repairs?'，补回 '+row.repairs+' 条':''):'，'+row.linked+' 个子页命中'+(c.query.form==='站内查证'?'提问词':'')
  const stats=row.error?'测试失败':row.passed+' 个测试通过'+count
  const selected=r&&row.revision===r.revision
  return '<div class="evidence"><b>'+E(row.action)+' '+E(row.revision?.slice(0,8))+(selected?' · 本轮采用':'')+'</b><small>'+E(stats)+'</small><p>'+E(row.reason)+'</p>'+(row.error?'<p class="warn">'+E(row.error)+'</p>':'')+'</div>'
 }).join('')
 const status=r?(r.language==='MoonBit'?'MoonFind · MoonBit ':'采集器 ')+E(r.revision.slice(0,8))+' · '+r.passed+' 个测试通过':'本轮未启用采集器'
 const program=r?'<h3>采集程序</h3><pre>'+E(r.program.code.join('\n'))+'</pre><h3>测试样本</h3>'+r.program.tests.map(t=>'<div class="evidence"><code>'+E(t.html)+'</code><p>预期　'+E(t.expect||'无匹配')+'</p></div>').join(''):''
 const scans=inspection?.scans?.map(s=>'<div class="evidence"><small>OCR 待核 · '+url(original(s.url,s.page),'第 '+s.page+' 页')+'</small><pre>'+E(s.excerpt)+'</pre></div>').join('')||''
 const attached=inspection?.routes?.map(s=>'<div class="evidence">'+url(s.url,s.title)+'</div>').join('')||''
 const extra=task?.expand?.length?'<p>补查词　'+E(task.expand.join('、'))+'</p>':''
 const sources=extra+(attached?'<h3>接口选取的附件</h3>'+attached:'')+(scans?'<h3>扫描识别</h3>'+scans:'')
 return '<details class="reader"><summary>'+status+'</summary>'+(inspection?.advice?'<p>'+E(inspection.advice)+'</p>':'')+(task?'<p>'+E(task.gap)+'</p>':'')+attempts+sources+program+(!r&&error?'<p class="warn">'+E(error)+'</p>':'')+'</details>'
}
function accessRows(c,refs){
 const trials=c.details?.trials||[]
 if(!trials.length&&['项目查证','站内查证','自编采集'].includes(c.query.form))return readerHistory(c)
 if(!trials.length)return '<p class="sub">'+(c.failures?'搜索入口不可用，暂用其他资料。':'搜索结果中未找到可读地址。')+'</p>'
 return '<div class="read-list">'+trials.map(r=>{
  if(!/^https:\/\/[A-Za-z0-9.-]+\//.test(r.url))return ''
  const host=r.url.split('/')[2]
  const source=r.status==='原文'?refs.find(s=>s.url===r.url&&s.kind===c.query.form&&(!r.page||s.page===r.page)):null
  const state=source?(c.query.form==='页眉识别'?'OCR 待复核':'引用原文'):r.status==='原文'?'读到原文，未引用':r.status
  return '<div>'+url(original(r.url,r.page||source?.page),host+(r.page?' · 第 '+r.page+' 页':''))+'<small class="'+(source?'agree':r.status==='原文'?'':'warn')+'">'+E(state)+'</small></div>'
 }).join('')+'</div>'+readerHistory(c)
}
function traceDetails(t){
 const [primary,...alternatives]=t.checks
 const reason=primary?.failures&&!primary.hits.length?'首选来源读取不全':!primary?.hits.length?'首选来源未命中':''
 const other=alternatives.filter(c=>c.hits.length)
 const alt=reason?'　'+reason+(other.length?'，其他途径找到材料':'，仍未补齐'):''
 return '<article class="panel note"><div class="head"><b>第 '+t.round+' 轮 · '+E(targetName(t.plan.target))+'</b><small>'+E(t.scope)+' · '+E(t.state)+'</small></div>'+
 '<div class="inset"><h3>'+E(t.plan.question)+'</h3>'+(t.finding?'<p>'+E(t.finding)+'</p>':'')+'<p class="sub">待查　'+E(t.gap)+'</p></div>'+
 (t.evidence.length?'<details><summary>查看依据 · '+t.evidence.length+' 条</summary>'+quotes(t.evidence)+'</details>':'')+
 '<details><summary>检索过程'+E(alt)+'</summary>'+t.checks.map((c,i)=>{
  const method=c.index.startsWith('archive')?'原文回查':c.details?medium(c.query.form):i===0?c.query.form:c.query.issuer?c.query.form:'跨公司查询 · '+c.query.form
  const status=(c.failures?'有读取失败　':'')+c.hits.length+' 份命中'
  if(trackedRead(c))return '<div class="evidence"><b>'+E(c.query.form)+'</b>　'+E(c.details?.search||c.query.issuer)+accessRows(c,t.evidence)+'</div>'
  return '<div class="evidence"><b>'+E(method)+'</b>　'+E(targetName(c.query.issuer))+'<small>'+E(status)+'　'+c.query.terms.map(E).join(' · ')+'</small></div>'
 }).join('')+'</details></article>'
}
function party(label){
 const n=part(label)
 return n?link(n.id):E(label)
}
function partnerMap(rows,people,focus){
 if(rows.length<2)return ''
 const pos=new Map(people.map(n=>[n,0]))
 // Only draw adjacent ranks. Cross-rank or cyclic observations remain in the evidence list.
 for(let pass=0;pass<people.length;pass++){
  let changed=false
  for(const {from,to} of rows)if(pos.get(to)<=pos.get(from)){pos.set(to,pos.get(from)+1);changed=true}
  if(!changed)break
  if(pass===people.length-1)return ''
 }
 // Keep a direct supplier beside its customer even if a second supplier has
 // a longer upstream chain. Work backwards so whole branches move together.
 for(const n of [...people].sort((a,b)=>pos.get(b)-pos.get(a))){
  const targets=rows.filter(r=>r.from===n).map(r=>pos.get(r.to))
  if(targets.length)pos.set(n,Math.min(...targets)-1)
 }
 const columns=1+Math.max(...pos.values())
 if(columns>6)return ''
 const index=n=>'actor'+people.indexOf(n)
 const direct=rows.filter(r=>pos.get(r.to)===pos.get(r.from)+1)
 activeGraph=direct.map(r=>[index(r.from),index(r.to)])
 const nodes=Array.from({length:columns},(_,i)=>'<div class="stack">'+people.filter(n=>pos.get(n)===i).map(n=>{
  const matches=direct.filter(l=>l.from===n||l.to===n)
  if(!matches.length)return ''
  const label=[...new Set(matches.map(l=>l.stage))].join(' · ')
  return '<a data-id="'+index(n)+'" class="node'+(focus===n?' focus':'')+'" href="#product/party-'+people.indexOf(n)+'"><strong>'+E(n)+'</strong><small>'+E(label)+'</small></a>'
 }).join('')+'</div>').join('')
 return '<section class="panel"><div class="head"><h2>上下游协作</h2><small>虚线为企业或品类关系，尚未确认用于 '+E(product.selection.model)+'。点主体查看依据。</small></div>'+
 '<div class="network"><div id="graph" class="graph product-graph" style="grid-template-columns:repeat('+columns+',minmax(0,1fr));min-width:'+columns*184+'px"><svg aria-hidden="true"></svg>'+nodes+'</div></div></section>'
}
function projectReading(s){
 if(!s)return ''
 const facts=s.observed.observations
 const list=kind=>facts.filter(f=>f.kind===kind)
 const steps=kind=>[...new Set(list(kind).map(x=>x.group))].map(group=>{
   const lines=list(kind).filter(x=>x.group===group)
   return '<details><summary>'+E(group)+'　'+lines.map(x=>E(x.field)).join(' → ')+'</summary>'+
    lines.map(x=>'<div class="evidence"><b>'+E(x.field)+'</b>　'+url(original(x.source.url,x.source.page),'第 '+x.source.page+' 页')+'<p>'+E(x.value)+'</p></div>').join('')+'</details>'
 }).join('')
 const procedure=steps('设计工序'),actual=steps('现场工序')
 const uncovered=s.comparison?list('设备实装').filter(f=>!s.comparison.items.some(m=>m.actual.includes(facts.indexOf(f)))):facts.filter(f=>['设备实装','设备计划'].includes(f.kind))
 const scope=list('项目范围').concat(list('验收状态'))
 const {learned:l,audit:a}=s
 const last=l.history.findLast(x=>x.improved&&x.revision===l.revision)
 const prior=l.history.find(x=>x.exact!=null)
 const reading=last?.hits!=null?'原文正例 '+last.hits+' / '+a.keep.length+'，误选 '+last.falseHits+'，其中留出页命中 '+last.held+' 条。':''
 const transfer=s.transfer?.covered?'与独立核读的 '+s.transfer.references+' 项对照，程序覆盖 '+s.transfer.covered.length+' 项原文，键和值都一致的有 '+s.transfer.exactFields.length+' 项。'+(prior&&prior.exact<s.transfer.exactFields.length?'本轮改进前有 '+prior.exact+' 项一致。':''):''
 return (procedure?'<h2 class="section">项目设计工序</h2><section class="panel flow">'+procedure+'</section>':'')+
  (uncovered.length?'<h2 class="section">其他设备记录</h2><section class="panel flow">'+quotes(uncovered.map(x=>x.source))+'</section>':'')+
  (actual?'<h2 class="section">现场工序线索</h2><section class="panel flow">'+actual+'</section>':'')+
  '<section class="panel reader">'+(scope.length?'<details><summary>项目范围和批复原文</summary>'+quotes(scope.map(x=>x.source))+'</details>':'')+
  '<details><summary>查看新来源与自测记录</summary><p>'+E(s.observed.next)+'</p>'+
  '<div class="read-list">'+s.routes.trials.filter(t=>t.title).map(t=>'<div>'+(t.status==='读取正文'?url(t.url,t.title):'<span>'+E(t.title)+'</span>')+'<small>'+E(t.status)+'</small></div>').join('')+'</div>'+
  '<h3>'+E(a.family)+'</h3><p>'+E(reading+transfer)+'</p><p>'+E(a.diagnosis)+'</p>'+
  (l.code?'<pre>'+E(l.code.join('\n'))+'</pre>':'<p class="warn">本轮没有通过验证的阅读程序。</p>')+'</details></section>'
}
function inventoryView({table:t,plan,profile,usage,editions,status,reread,lookup},study){
 const {audit}=usage
 const tableUrl=(page,label)=>url(original(t.source.url,page),label)
 const report=study?.comparison
 const c=report?.budgetSource.digest===t.source.digest&&report?.items.length===t.rows.length&&report.items.every((row,i)=>row.name===t.rows[i].name&&row.budget===t.rows[i].count)?report:null
 const facts=study?.observed.observations||[]
 const ref=(indices,empty)=>indices.map(i=>{
   const f=facts[i]
   return url(original(f.source.url,f.source.page),f.value)
 }).join(' / ')||empty
 const groups=t.groups.map(g=>{
  const rows=t.rows.filter(r=>r.section===g.name)
  const sum=rows.reduce((n,r)=>n+r.count,0)
  const caption=g.unused?rows.length+' / '+g.rows+' 项 · 待核':rows.length+' 项 · '+sum+' '+E(rows[0]?.unit)
  const items=rows.map(r=>{
   const m=c?.items[t.rows.indexOf(r)]
   const diff=m?.comparison==='名称有差异'?'<small>环评列作 '+E(facts[m.design[0]].field)+'</small>':''
   return '<tr><td>'+E(r.name)+diff+'</td><td>'+tableUrl(r.page,r.count+' '+r.unit)+'</td>'+(m?'<td>'+ref(m.design,'—')+'</td><td class="'+(m.comparison==='名称数量一致'?'':'warn')+'">'+E(m.comparison)+'</td><td>'+ref(m.actual,'待核')+'</td>':'')+'</tr>'
  }).join('')
  return '<details><summary>'+E(g.name||'未分组')+'<small>'+caption+'</small></summary>'+(items?
   '<div class="compare"><table><thead><tr><th>设备及规格</th><th>预算</th>'+(c?'<th>环评增量</th><th>对照</th><th>实装线索</th>':'')+'</tr></thead><tbody>'+items+'</tbody></table></div>':'<p>这组明细还未读回。</p>')+'</details>'
 }).join('')
 const gaps=study?'<p class="warn">'+E(study.observed.gap)+'</p>':''
 const summary=c?'<p>'+c.equal+' 项名称数量一致，'+c.quantities+' 项数量有差异，'+c.names+' 项名称有差异，'+c.unresolved+' 项待匹配。</p>':''
 const extra=c?.other.length?'<details><summary>环评中未对应到预算的设备</summary>'+c.other.map(i=>'<p>'+E(facts[i].field)+' '+ref([i],'')+'</p>').join('')+'</details>':''
 const total=t.balanced?'拟购合计 '+t.count+' '+E(t.rows[0].unit):'合计待核 · 已读 '+t.rows.length+' 项'
 const rows=items=>items.map(f=>'<details><summary>'+E(f.claim)+'</summary>'+quotes(f.sources)+'</details>').join('')
 const matches=editions.filter(v=>v.sameRows&&v.balanced&&!v.extra&&!v.missed).length
 const trail=(usage.receipts?'同表各版在历史摘录中留有 '+audit.sameScheduleInExcerpts+' 条完整明细。':'缺少对应原件的历史摘录。')+
  '同一组检索词用旧方法读到 '+t.task.read+' 项，本次读到 '+t.rows.length+' 项。另有 '+matches+' 个版本核对一致，同源版本不重复计证。'
 const code=t.collector?.program.code
 const process=reread?.review
 return '<section class="panel note inventory"><div class="inset"><h2>'+E(plan.project)+'</h2><p class="sub">'+E(plan.reason)+'</p>'+summary+gaps+'</div>'+
  '<div class="head"><b>'+(c?'逐项核对':'设备购置预算')+'</b><span>'+total+'　'+tableUrl(t.totalPage||t.rows[0]?.page,'核对合计')+'</span></div>'+groups+extra+'</section>'+projectReading(study)+
  '<h2 class="section">项目进展</h2><section class="panel flow">'+rows(status.findings)+(study?'':'<p class="inset warn">'+E(status.missing)+'</p>')+'</section>'+
  (process?.findings.length?'<h2 class="section">公司工艺资料</h2><section class="panel flow">'+rows(process.findings)+'<p class="inset warn">'+E(process.missing)+'</p></section>':'')+
  '<section class="panel reader"><details><summary>查看复查过程</summary><p>'+profile.documents+' 份存量资料中，'+profile.pdfs+' 份有 PDF 原件。'+profile.tables+' 张候选表去重后有 '+audit.schedules+' 张，'+audit.rows+' 条明细中有 '+audit.inExcerpts+' 条见于历史摘录。</p><p>'+trail+'</p>'+
  (!study&&(lookup.web?.failures?.length||lookup.web?.error)?'<p class="warn">跨站检索未完成，仍缺少独立来源。</p>':'')+
  (reread?.error?'<p class="warn">'+E(reread.error)+'</p>':'')+
  '<div class="read-list">'+editions.map(v=>'<div>'+url(original(v.url,v.page),v.date+' · 第 '+v.page+' 页')+'<span>'+(!v.sameRows?'版本有差异':v.matched+' 项匹配')+'</span></div>').join('')+'</div>'+
  (code?'<h3>MoonFind 采集器</h3><pre>'+E(code.join('\n'))+'</pre>':'')+'</details></section>'
}
function productView(id){
 if(!product)return heading('单品追查','尚未选定产品')+'<a href="#research">返回自主研究</a>'
 const p=product.selection,stage=stages[+id],steps=product.steps.slice().reverse()
 const links=product.links||[]
 const focus=steps.filter(t=>t.plan.stage===stage)
 const scans=steps.filter(t=>t.checks.some(trackedRead))
 const inventory=id==='inventory'&&(product.inventory||product.study)
 const access=id==='lookup'
 const nav='<div class="tags"><a href="#product" class="'+(!access&&!inventory&&!stage?'active':'')+'">协作网络</a>'+stages.map((s,i)=>'<a href="#product/'+i+'" class="'+(stage===s?'active':'')+'">'+s+'</a>').join('')+((product.inventory||product.study)?'<a href="#product/inventory" class="'+(inventory?'active':'')+'">设备明细</a>':'')+(scans.length?'<a href="#product/lookup" class="'+(access?'active':'')+'">跨站查证</a>':'')+'</div>'
 const title='<p class="kicker"><a href="#paths">产业链</a>　/　<a href="#research">自主研究</a>　/　单品追查</p>'+heading(productTitle(),journal.epoch+' · '+product.rounds+' 轮 · '+steps.length+' 个问题')+nav
 if(inventory)return title+(product.inventory?inventoryView(product.inventory,product.study):'<p class="warn">'+E(product.study.observed.gap)+'</p>'+projectReading(product.study))
 if(access&&scans.length)return title+scans.map(t=>{
  const c=t.checks.find(trackedRead)
  return '<article class="panel note"><div class="head"><b>第 '+t.round+' 轮 · '+E(c.query.form)+'　'+E(c.details?.search||c.query.issuer)+'</b><a href="#product/'+stages.indexOf(t.plan.stage)+'">'+E(t.plan.stage)+'追查</a></div><div class="inset"><h3>'+E(t.plan.question)+'</h3>'+accessRows(c,t.evidence)+'<p>'+E((t.finding&&!t.evidence.some(s=>s.kind===c.query.form)?'其他材料　':'')+(t.scope==='旁证'?'旁证　':'')+(t.finding||t.gap))+'</p></div></article>'
 }).join('')
 if(stage)return title+(focus.length?focus.map(traceDetails).join(''):'<p class="inset">尚未开展这一环节的调查。</p>')
 const rows=links.slice().sort((a,b)=>stages.indexOf(a.stage)-stages.indexOf(b.stage))
 const ties=rows.filter(l=>l.scope!=='型号')
 const people=[...new Set(ties.flatMap(l=>[l.from,l.to]))]
 const actor=/^party-\d+$/.test(id)?people[+id.slice(6)]:''
 const group=(name,list)=>!list.length?'':'<h2 class="section">'+name+'</h2><section class="panel flow">'+list.map(l=>
  '<details><summary><span>'+E(l.from)+'　→　'+E(l.to)+'</span><small>'+E(l.scope)+' · '+E(l.state)+'</small><p>'+E(l.item)+'</p></summary>'+
  '<p class="sub">'+party(l.from)+' → '+party(l.to)+'　<a href="#product/'+stages.indexOf(l.stage)+'">查看'+E(l.stage)+'追查</a></p>'+quotes(l.evidence)+'</details>').join('')+'</section>'
 if(actor)return title+group(E(actor)+' · 相关依据',ties.filter(l=>l.from===actor||l.to===actor))+'<a href="#product">返回协作网络</a>'
 return title+'<section class="panel note"><div class="inset"><b>'+party(p.evidence[0].issuer)+'</b>　'+E(p.reason)+'</div><details><summary>选品原文</summary>'+quotes(p.evidence)+'</details></section>'+
 '<div class="three">'+stages.map((s,i)=>{
  const inquiries=steps.filter(t=>t.plan.stage===s)
  const best=rows.find(l=>l.stage===s&&l.scope==='型号'&&l.evidence.some(e=>e.kind))||rows.find(l=>l.stage===s&&l.scope==='型号')||inquiries.find(t=>t.scope==='型号')||inquiries.find(t=>t.scope==='品类'||t.scope==='企业')
  const hint=best?.item||best?.finding||inquiries[0]?.gap||'尚未追查'
  return '<a class="node" href="#product/'+i+'"><div class="pair"><strong>'+s+'</strong><small class="'+(best?.scope==='型号'?'agree':'warn')+'">'+E(best?.scope||'待查')+'</small></div><p>'+E(hint)+'</p></a>'
 }).join('')+'</div>'+group('直接提到该型号',rows.filter(l=>l.scope==='型号'))+
 partnerMap(ties,people,p.evidence[0].issuer)+group('逐条核对',ties)
}
function sourceView(id){
 const selected=kinds.find((_,i)=>id==='source-'+i)
 const chosen=selected?[selected]:kinds
 const refs=new Set(studies.flatMap(n=>n.evidence.map(s=>s.digest)))
 const docs=new Map()
 for(const r of journal.origins||[])if(chosen.includes(r.kind))docs.set(r.url,{...r,subject:r.issuer,used:false})
 const records=studies.filter(n=>n.checks.some(c=>chosen.includes(c.details?.request.kind)))
 for(const n of records)for(const c of n.checks){
   if(!chosen.includes(c.details?.request.kind))continue
   for(const d of c.details.documents){
     if(excluded.has(d.url))continue
     const k=d.url
     if(!docs.has(k))docs.set(k,{...d,kind:c.query.form,subject:c.query.issuer,used:false})
     if(c.details.reused.includes(d.url))docs.get(k).used=true
   }
 }
 const nav=kinds.map((k,i)=>'<a class="'+(selected===k?'active':'')+'" href="#research/source-'+i+'">'+medium(k)+'</a>').join('')
 const links=[...docs.values()].map(d=>'<div class="evidence"><small>'+[typeName(d),new URL(d.url).hostname,refs.has(d.digest)?'已引用':'可复查',d.used?'已复用':''].filter(Boolean).map(E).join(' · ')+'</small>'+subjectLink(d.subject)+url(d.url,d.title)+'</div>').join('')
 const cited=records.filter(n=>n.evidence.some(s=>chosen.includes(s.kind)))
 return '<div class="tags section">'+nav+'</div><section class="panel section"><details'+(selected?' open':'')+'><summary>来源目录 · '+docs.size+' 份</summary><p class="sub">按网址列出可复查的材料。专利报道和公开文本分开标注，论文只读取题名与作者单位。客户认证检索也会保留尚未指明客户的材料。</p>'+links+'</details></section>'+
 (cited.length?cited.map(noteCard).join(''):'<p class="inset">还没有可引用的材料。</p>')+
 (records.length>cited.length?'<details><summary>尚未引用这类材料的追查 · '+(records.length-cited.length)+'</summary>'+records.filter(n=>!cited.includes(n)).map(noteCard).join('')+'</details>':'')
}
function noteCard(n){
 const both=n.state==='互补'||n.state==='互证'
 const state=n.state==='互证'?'同一事实互证':n.state==='互补'?'不同事实互补':n.state==='单方'?'单方披露':n.state
 const sources=n.evidence.map(s=>'<div class="evidence"><small>'+stamp(s)+'</small>'+
   url(original(s.url,s.page),s.title)+'<p class="excerpt">'+E(s.text)+'</p></div>').join('')
 const checks=n.checks.map(c=>{
   const org=nodes[c.query.issuer]?.name||mentioned.get(c.query.issuer)||c.query.issuer||'跨公司'
   if(c.details){
     const info=c.details
     const skipped=info.documents.filter(d=>excluded.has(d.url)).length
     return '<div class="evidence">'+E(org)+' · '+medium(info.request.kind)+' '+E(info.request.topic)+'<small>'+info.documents.length+' 份命中'+(skipped?' / 排除 '+skipped+' 份':'')+(info.reused.length?' / 复用 '+info.reused.length+' 份':'')+(c.failures?' / '+c.failures+' 次读取失败':'')+'</small>'+info.documents.filter(d=>!excluded.has(d.url)).map(d=>url(d.url,d.title)).join('<br>')+'</div>'
   }
   const route=c.index.startsWith('https://np-anotice-')?'东方财富':c.index?'巨潮资讯':'索引不可用'
   return '<div class="evidence">'+E(org)+' · '+E(c.query.form)+'<small>'+route+'　'+c.matches+' 份候选 / '+c.attempts+' 份尝试 / '+c.hits.length+' 份正文命中'+(c.failures?' / '+c.failures+' 次读取失败':'')+'</small></div>'
 }).join('')
 const relatedLead=trails.find(t=>t.wave===n.wave&&t.layer===n.layer&&t.name===n.lead)
 const lead=n.lead?part(n.lead):null
 const follow=n.lead?'　延伸到 '+(relatedLead?subjectLink(relatedLead.b):lead?link(lead.id):E(n.lead)):''
 const failed=n.checks.reduce((m,c)=>m+c.failures,0)
 return '<article class="panel note"><div class="head"><div>'+subjectLink(n.a)+(trailFor(n)?' · 同页提及 · ':' → ')+subjectLink(n.b)+'</div><small>第 '+n.wave+' 轮　'+E(n.layer)+'　<span class="'+(both?'agree':'warn')+'">'+E(state)+'</span></small></div>'+
 '<div class="inset"><h3>'+E(n.plan.question)+'</h3>'+
 (n.finding?'<p>'+E(n.finding)+'</p>':'')+
 '<p class="sub"><b>待查</b>　'+E(n.gap)+follow+'</p></div>'+
 (sources?'<details><summary>查看依据 · '+n.evidence.length+' 条</summary>'+sources+'</details>':'')+
 '<details><summary>查看检索过程'+(failed?' <span class="warn">有 '+failed+' 次读取失败</span>':'')+'</summary><small>'+n.plan.terms.map(E).join(' · ')+'</small>'+checks+'</details></article>'
}
function related(ids){
 const list=studies.filter(n=>ids.some(id=>mentions(n,id)))
 if(!list.length)return ''
 const latest=layers.map(l=>list.find(n=>n.layer===l&&n.finding)).filter(Boolean)
 const evidence=latest.map(n=>'<details><summary>'+n.layer+' · '+E(n.finding)+'</summary>'+noteCard(n)+'</details>').join('')
 return '<h2 class="section">相关追查</h2>'+(evidence?'<section class="panel">'+evidence+'</section>':noteCard(list[0]))+
 '<p><a href="#research'+(ids.length===1?'/org-'+ids[0]:'')+'">查看'+(ids.length===1?'该企业':'全部')+'研究 →</a></p>'
}
function research(id){
 if(!journal)return heading('自主研究','缺少研究文件，请重新同步 MoonProp 数据。')
 const sources=id==='sources'||/^source-[0-5]$/.test(id)
 const filter=layers[+id]
 const org=id?.startsWith('org-')?id.slice(4):''
 const scoped=Object.hasOwn(nodes,org)||mentioned.has(org)
 const sub=studies.filter(n=>scoped?mentions(n,org):filter?n.layer===filter:id==='confirmed'?n.state==='互证':id==='cross'?['互补','互证','冲突'].includes(n.state):id==='leads'?!!trailFor(n):true)
 const count=new Set(sub.flatMap(n=>n.evidence.map(s=>s.digest))).size
 const buttons=[['all','全部'],...layers.map((l,i)=>[String(i),l]),['sources','按资料查'],['cross','跨主体对照'],['confirmed','同一事实互证'],['leads','沿新线索追查']]
 return heading(scoped?E(mentioned.get(org)||nodes[org]?.name)+' · 自主研究':'自主研究',journal.epoch+' · '+journal.completed+' 轮'+(sources?'':' · '+sub.length+' 个问题 · '+count+' 份材料'))+
 '<div class="tags">'+productLink()+buttons.map(([k,l])=>'<a href="#research/'+k+'" class="'+(k===(sources?'sources':id||'all')?'active':'')+'">'+l+'</a>').join('')+(scoped&&!mentioned.has(org)?link(org):'')+'</div>'+
 (sources?sourceView(id):'<p class="sub section">箭头表示出发时的关系。各条判断由 MoonTown 根据页段生成，仍待核读。互补指不同来源各说明一部分，不能认定属于同一产品或产线。</p>'+
 (id==='leads'?'<section class="panel"><details open><summary>从原文找到 '+trails.length+' 条待核线索</summary><p class="sub">仅表示在该主体的披露页看到新名称，不推断交易方向或集团归属。</p>'+trails.map(t=>'<div class="evidence">'+subjectLink(t.a)+' · '+subjectLink(t.b)+'　'+url(original(t.url,t.page),'第 '+t.wave+' 轮原文')+'<small>'+(studies.some(n=>trailFor(n)===t)?'已追查':'待追查')+'</small></div>').join('')+'</details></section>':'')+
 (sub.length?sub.map(noteCard).join(''):'<p class="inset">这个方向还没有追查记录。</p>'))
}
const rel=new Map(), incoming={}, outgoing={}
for (const id of Object.keys(nodes)){incoming[id]=new Set(); outgoing[id]=new Set()}
for (const e of edges){
  const key=e.from+'>'+e.to
  if(!rel.has(key))rel.set(key,[])
  rel.get(key).push(e)
  incoming[e.to].add(e.from)
  outgoing[e.from].add(e.to)
}
const relation=(a,b)=>rel.get(a+'>'+b)||[]
const degree=id=>outgoing[id].size+incoming[id].size
const strong=e=>e.reporter||e.kind==='客户'
const linked=new Set(edges.filter(strong).flatMap(e=>[e.from,e.to]))
const titled=(id,feature,routeIndex)=>'<a class="node'+(feature?' focus':'')+'" data-id="'+id+'" href="#org/'+id+'"><strong>'+name(id)+'</strong><small>'+E(id==='002916'&&routeIndex===0?'板卡加工':titles[id]||nodes[id].full)+'</small></a>'
const titles={
 'n88a34073482072':'供气合同共同签约方','603005':'封装测试','002185':'封装测试 · 合并披露','688213':'图像传感器设计',
 '605358':'硅片与功率器件','688368':'电源管理芯片','688797':'精密零部件及服务','300395':'石英材料',
 '688801':'AI 加速卡及模组',TX:'直接客户',TT:'板卡加工',
 '688605':'精密工艺部件','688072':'薄膜沉积设备','688012':'刻蚀设备','688249':'晶圆代工','688352':'显示驱动封测','000725':'显示面板 · 集团口径',
 JC:'显示驱动芯片设计',NOVA:'显示驱动芯片设计',ZHLX:'硅片材料','688783':'硅片材料','688126':'硅片','688545':'湿电子化学品','688019':'抛光材料','688120':'CMP 设备',
 '688981':'晶圆制造','688691':'定制与设计服务','301269':'EDA 软件','688409':'设备部件','688652':'温控与工艺设备','688825':'存储 · 集团口径',YMTC:'存储制造',
 '002916':'封装基板','688362':'封装与测试','688372':'独立测试','688099':'多媒体 SoC',MI:'终端品牌',
 '688721':'掩模版','688549':'电子化学品','688469':'特色工艺制造',NIO:'模块供货协议','601133':'洁净室工程','688596':'工艺供应系统',
 '688809':'探针卡','002436':'封装基板与电路板','688820':'先进封装','603986':'存储与控制芯片',CX:'存储 · 披露简称',
 '688802':'GPU','n188ff700b28759':'系统集成','688041':'处理器','000977':'服务器',
 AIR:'阀类部件',XING:'阀类部件',BIC:'中试及量产线验证',
 '688498':'光芯片',XC:'光模块',CANON:'光刻设备',NIKON:'光刻设备'
}
// Only draw documented pairs. The articles below explain why a path is not a bill of materials.
const routes=[
 ['图像传感器','688213','n88a34073482072>688249,603005,002185>688213','n88a34073482072:688249 688249:688213 603005:688213 002185:688213',
 '晶合与思特威各自披露了背照式图像传感器平台合作。思特威在 2021 年前九个月向晶方和华天采购封装测试。','供气合同有两家供方。未确认实际供气范围，也无法将两家封测厂对应到该平台的同一款芯片。'],
 ['AI 板卡','688801','002916,TT>688801>TX','002916:688801 TT:688801 688801:TX',
 '2025 年燧原向两家企业采购板卡加工，合计 1.61 亿元。对腾讯科技（深圳）的加速卡及模组销售为 7.68 亿元。','三家直接材料供应商以代号出现。没有证据把某家加工的某一批板卡对应到腾讯订单。'],
 ['显示驱动','JC','688249,688352>JC>000725','688249:JC 688352:JC JC:000725',
 '集创北方同时向晶圆厂和封测厂采购。两家在 2021 年都披露了对它的销售。','代工与封测落在同一类产品。还缺能把两笔交易和京东方订单对应到同一料号的资料。'],
 ['零件到晶圆厂','688605','688605>688012,688072>688249>JC','688605:688012 688605:688072 688012:688249 688072:688249 688249:JC',
 '设备厂向先锋采购不同工艺件。晶合在采购端分别披露了刻蚀机和化学沉积设备。','不同报告期的配套关系不能证明某台机器用了哪一批零件。'],
 ['晶圆厂配套','688981','301269,688126,688019>688981>688691,688099','301269:688981 688126:688981 688019:688981 688981:688691 688981:688099',
 'EDA、硅片与抛光材料三类投入汇到晶圆制造。右侧是委外生产的设计方。','集团覆盖多家工厂。具体每家工厂可用的工艺、软件版本及材料组合仍待确认。'],
 ['封测到终端','688099','002916>688362,688372>688099>MI','002916:688362 688362:688099 688372:688099 688099:MI',
 '甬矽采购基板，晶晨既使用封测也使用独立测试。终端品牌可能通过代工方采购。','小米采购发生得更早，不能推定右侧产品使用左侧企业的基板。'],
 ['存储制造','YMTC','601133,688596,688019>YMTC','601133:YMTC 688596:YMTC 688019:YMTC',
 '洁净室、高纯介质供应和耗材是产线的不同投入。厂务服务可能由工程总包承接。','长江存储的终端品牌采购、分销商和具体颗粒型号尚待追查。'],
 ['车用功率','688469','688721,688549,601133>688469>NIO','688721:688469 688549:688469 601133:688469 688469:NIO',
 '芯联集成连接材料、洁净室建设与整车厂自研模块的生产。','蔚来披露的是供货协议。还缺车型、产量和批次交付，左侧企业没有被指定为该模块的供应商。'],
 ['测试验证','688809','002436>688809>688820,603986,CX','002436:688809 688809:688820 688809:603986 688809:CX',
 '探针卡企业一边采购，一边进入封测和存储客户的验证流程。','验证状态只适用于文件中的产品与时点，不能用另一款产品的订单替代。'],
 ['算力芯片','688802','688041,688802>000977,n188ff700b28759','688041:000977 688802:n188ff700b28759',
 '两家处理器企业分别披露过服务器或系统公司的采购。','这里能看到直接销售对象。匿名的上游代工厂和最终使用单位仍不能确定。'],
 ['特色代工','688469','605358>688469>688368','605358:688469 688469:688368',
 '2025 年，立昂微列芯联集成为客户，晶丰明源列芯联集成为供应商。两端各有独立年报。','无法由交易总额反推具体硅片的去向，也不能用金额差估算利润。'],
 ['石英与零件','688797','300395>688797>000725','300395:688797 688797:000725',
 '臻宝科技的 2025 年交易方表同时出现供应商菲利华和客户京东方。','晶圆和面板产线都需要精密部件。公司口径无法归到同一条线，需核对产品与使用地。'],
 ['光通信','688498','688498>XC','688498:XC',
 '苏州旭创将 2020 年采购的 25G 光芯片加工成光模块。','2021 年未续购该 MWDM 产品。历史交易无法证明持续供货。']
]
let activeGraph=null
function evidence(entries){
 return entries.slice().sort((a,b)=>(b.time||b.doc||'').localeCompare(a.time||a.doc||'')).map(e=>{
  const period=e.time?e.time:(e.doc?e.doc+' 年文件':'公告')
  const label=e.reporter?name(e.reporter)+'披露 · '+(e.side==='销'?'销售给':'采购自')+' '+E(e.raw):E(e.kind)
  const value=e.amount?'　'+E(e.amount)+(e.share?'　占比 '+E(e.share):''):''
  return '<div class="evidence"><div>'+label+value+'</div><small>'+period+'　'+E(e.item)+' '+url(e.url,e.reporter?'交易方表':'原始材料')+'</small></div>'
 }).join('')
}
function routeView(key){
 const i=Object.hasOwn(routes,Number(key))?Number(key):0
 const [label,focus,chain,pairs,found,gap]=routes[i]||routes[0]
 const steps=chain.split('>').map(s=>s.split(','))
 activeGraph=pairs.split(' ').map(s=>s.split(':'))
 const lines=activeGraph.map(([a,b])=>{
   const list=relation(a,b)
   return '<details><summary>'+name(a)+' → '+name(b)+'<small>'+[...new Set(list.map(e=>e.kind))].join(' · ')+'</small></summary>'+evidence(list)+'</details>'
 }).join('')
 return heading('国内半导体产业链',S.roles+' 个细分环节　/　'+S.regions+' 个区域样本　/　'+S.clientPairs+' 对初始交易或客户关系')+
 '<div class="tags">'+productLink()+routes.map((r,j)=>'<a class="'+(j===i?'active':'')+'" href="#paths/'+j+'">'+r[0]+'</a>').join('')+'</div>'+
 '<section class="panel"><div class="head"><h2>'+label+'</h2><small>供给方 → 使用方　虚线表示合同、合作或验证　点企业看已知上下游</small></div>'+
 '<div id="graph" class="graph" style="grid-template-columns:repeat('+steps.length+',minmax(0,1fr))"><svg aria-hidden="true"></svg>'+steps.map(g=>'<div class="stack">'+g.map(id=>titled(id,id===focus,i)).join('')+'</div>').join('')+
 '</div><div class="caption"><div><b>能确认</b>'+found+'</div><div><b>还缺什么</b>'+gap+'</div></div></section>'+
 '<h2 class="section">逐条核对</h2><section class="panel">'+lines+'</section><p class="sub">各条线分别有来源，跨年路径不表示当前连续供货。交易方表未细分具体产品。'+
 '<a href="#gaps">查看样本范围和缺口 →</a></p>'+related(steps.flat())
}
function draw(){
 const graph=by('graph')
 if(!graph||!activeGraph)return
 const host=graph.getBoundingClientRect(),vert=!graph.classList.contains('product-graph')&&matchMedia('(max-width:650px)').matches
 const svg=graph.querySelector('svg')
 const pos=id=>graph.querySelector('[data-id="'+id+'"]').getBoundingClientRect()
 const marker='<defs><marker id="arr" markerWidth="6" markerHeight="6" refX="5" refY="3" orient="auto" viewBox="0 0 6 6"><path d="M0,0 L6,3 L0,6 Z" fill="#508f86"/></marker></defs>'
 svg.innerHTML=marker+activeGraph.map(([a,b])=>{
   const left=pos(a),right=pos(b), x=(vert?left.left+left.width/2:left.right)-host.left,y=(vert?left.bottom:left.top+left.height/2)-host.top
   const u=(vert?right.left+right.width/2:right.left-3)-host.left,v=(vert?right.top-3:right.top+right.height/2)-host.top
   const dx=vert?0:(u-x)*0.54,dy=vert?(v-y)*0.54:0
   return '<path d="M'+[x,y]+' C'+[x+dx,y+dy,u-dx,v-dy,u,v]+'" stroke="#508f86" stroke-width="1.65" '+(relation(a,b).some(e=>strong(e)||e.kind==='采购')?'':'stroke-dasharray="5 4"')+' fill="none" marker-end="url(#arr)"/>'
 }).join('')
}
function org(id){
 if(!Object.hasOwn(nodes,id))return routeView()
 const n=nodes[id],cnt=counts[id]
 const side=(which,title)=>{
   const ids=[...which[id]],list=ids.map(x=>[x,which===incoming?relation(x,id):relation(id,x)])
   list.sort((a,b)=>Number(b[1].some(strong))-Number(a[1].some(strong))||b[1].length-a[1].length)
   return '<section class="panel"><div class="head"><h2>'+title+'</h2><small>'+list.length+' 个称谓</small></div>'+
     (list.map(([x,es])=>'<details><summary>'+name(x)+' <small>'+[...new Set(es.map(e=>e.kind))].join(' · ')+'</small></summary><a href="#org/'+x+'">继续追查 '+name(x)+' →</a>'+evidence(es)+'</details>').join('')||'<div class="inset">当前资料没有对应记录。</div>')+'</section>'
 }
 const inProduct=product&&(product.selection.evidence[0].code===id||product.links?.some(l=>l.from===n.name||l.to===n.name))
 return '<p class="kicker"><a href="#paths">产业链</a>　/　主体关系　'+(inProduct?productLink():'')+'</p>'+heading(name(id),E([n.code,n.region?'注册地 · '+n.region:''].filter(Boolean).join('　')))+
 '<div class="panel inset"><p>'+E(n.full)+'　'+(n.url?url(n.url,'档案或出处'):'')+'</p>'+(n.business?'<p class="sub">'+E(n.business)+'</p>':'')+
 '<div class="row">'+n.roles.map(i=>'<a href="#role/'+i+'">'+roles[i].name+' →</a>').join('')+'</div></div>'+
 '<div class="twocol">'+side(incoming,'上游供给与服务')+side(outgoing,'下游客户与验证方')+'</div>'+
 '<p class="section sub">'+(cnt?url(cnt.url,'查看该主体交易方表')+'　'+cnt.count+' 行中 '+cnt.named+' 行已连接，'+cnt.masked+' 行匿名，'+cnt.unresolved+' 行称谓待核。':S.unknown.includes(id)?'本次未取得完整交易方表。':'当前主体未作为交易方表的独立采集对象。')+' 关联方的披露也会列入。企业其他业务可能同时出现。注册地不代表工厂所在地。</p>'+related([id])
}
function matrix(key){
 const [filter,a,b]=(key||'').split('-')
 const mode=['money','year'].includes(filter)?filter:'all'
 const grid=lanes.map(()=>lanes.map(()=>new Map())),pairs=new Map(),ups=new Set(),downs=new Set()
 const groups=id=>new Set(nodes[id].roles.map(i=>roles[i].lane))
 for(const e of edges){
   if(!strong(e)||!nodes[e.from].roles.length||!nodes[e.to].roles.length)continue
   if(mode==='money'&&!e.reporter)continue
   if(mode==='year'&&e.time!=='2025-12-31')continue
   const pair=e.from+'>'+e.to
   if(!pairs.has(pair))pairs.set(pair,[])
   pairs.get(pair).push(e);ups.add(e.from);downs.add(e.to)
   for(const i of groups(e.from))for(const j of groups(e.to))grid[i][j].set(pair,pairs.get(pair))
 }
 const both=[...ups].filter(id=>downs.has(id))
 const body=grid.map((row,i)=>'<tr><th scope="row">'+lanes[i][0]+'</th>'+row.map((es,j)=>{
   const n=es.size
   const here=String(i)===a&&String(j)===b
   return '<td>'+(n?'<a class="'+(here?'pick':'')+'" style="--strength:'+Math.min(.42,.055+.073*Math.log(n))+'" aria-label="'+lanes[i][0]+'供给'+lanes[j][0]+'，'+n+' 对" href="#matrix/'+mode+'-'+i+'-'+j+'">'+n+'</a>':'<span>·</span>')+'</td>'
 }).join('')+'</tr>').join('')
 const links=/^[0-8]$/.test(a)&&/^[0-8]$/.test(b)?grid[a][b]:undefined
 const results=links instanceof Map?[...links].map(([pair,es])=>{
   const [l,r]=pair.split('>')
   return '<details><summary>'+name(l)+' → '+name(r)+' <small>'+es.length+' 条记录</small></summary><div class="row">'+link(l)+link(r)+'</div>'+evidence(es)+'</details>'
 }).join(''):''
 const chart='<div class="panel matrix"><table><thead><tr><th>供给方 ↓　使用方 →</th>'+lanes.map(l=>'<th scope="col">'+l[0]+'</th>').join('')+'</tr></thead><tbody>'+body+'</tbody></table></div>'
 return heading('全链关系','初始样本 · '+pairs.size+' 对具名关系　/　'+both.length+' 个主体两端都可追查')+
 '<div class="tags">'+[['all','交易与客户材料'],['money','交易方表'],['year','仅 2025 年末交易方表']].map(([m,t])=>'<a href="#matrix/'+m+'" class="'+(mode===m?'active':'')+'">'+t+'</a>').join('')+'</div>'+
 (results?'<h2 class="section">'+lanes[a][0]+' → '+lanes[b][0]+'</h2><p><a href="#matrix/'+mode+'">返回全链关系</a></p><section class="panel">'+results+'</section>':chart+
 '<p class="sub">点数字查看具名关系。行列按双方在产业中的角色归类，多角色企业可以出现在多格，不能跨格求和。只看两端都已归类的主体。点号表示未收录。实际交易品类以原文为准。</p>'+
 '<h2 class="section">在以上样本中，上下游两端都有记录</h2>'+chip(both))
}
function rolesView(){
 return heading('环节与配套','按工作内容查找合作方。主体可跨多个环节。')+
 '<div class="three">'+lanes.map(([name,desc],g)=>'<section class="panel"><div class="cardbody"><h2>'+name+'</h2><small>'+desc+'</small></div>'+roles.map((r,i)=>r.lane===g?'<a class="cardlink" href="#role/'+i+'"><div class="pair">'+r.name+'<small>'+r.ids.length+' 家 ›</small></div><small>'+r.ids.slice(0,3).map(id=>E(nodes[id].name)).join('、')+'</small></a>':'').join('')+'</section>').join('')+'</div>'
}
function role(i){
 const r=roles[i];if(!r)return rolesView()
 return '<p class="kicker"><a href="#roles">环节与配套</a>　/　'+lanes[r.lane][0]+'</p>'+heading(r.name,'按企业主营与行业角色整理，需进一步核查具体产品')+
 '<section class="panel caption"><div><b>需要配合</b>'+r.input+'</div><div><b>可能服务</b>'+r.output+'</div></section>'+
 '<p>'+lanes[r.lane][2]+'</p><section class="panel list">'+r.ids.slice().sort((a,b)=>degree(b)-degree(a)).map(id=>'<a href="#org/'+id+'"><div class="pair"><strong>'+name(id)+'</strong><small>'+(degree(id)?'上游 '+incoming[id].size+'　下游 '+outgoing[id].size+' ›':'待查对应关系')+'</small></div><small>'+E(nodes[id].business||nodes[id].full)+'</small></a>').join('')+'</section>'
}
function cities(){
 return heading('产业集群','区域材料与公司线索分列，项目立项不代表建成投产。')+
 '<div class="tags"><a href="#fabs">晶圆厂地图</a><a href="#fabs/yrd">长三角</a><a href="#fabs/prd">珠三角</a></div>'+
 '<div class="three">'+regions.map(([place,field,scope,src,ids])=>'<section class="panel cardbody"><small class="kicker">'+place+'</small><h3>'+field+'</h3><p>'+scope+'</p><small>'+url(src,'地方材料')+'</small>'+chip(ids)+'</section>').join('')+'</div>'
}
function gaps(){
 const buckets=[['具名并连线',S.named,'#067565'],['匿名或代号',S.masked,'#8393a1'],['称谓待核',S.unresolved,'#c07434']]
 return heading('数据缺口',S.date+'　研究快照')+
 '<section class="panel inset"><h2>主要客户及供应商披露</h2><p>选取 '+S.jobs+' 家企业，读到 '+S.successful+' 家的完整页面，共 '+S.rows+' 条分期记录。'+S.amountPairs+' 对具名关系有披露金额。</p>'+
 '<div class="bars">'+buckets.map(([_,n,c])=>'<i style="background:'+c+';width:'+n/S.rows*100+'%"></i>').join('')+'</div><div class="metrics">'+buckets.map(([s,n,c])=>'<div><small><i style="background:'+c+'"></i>'+s+'</small><b>'+n.toLocaleString()+'　'+(n/S.rows*100).toFixed(1)+'%</b></div>').join('')+'</div>'+
 '<p class="section sub">分母是披露行数，同一交易方会跨期重复。链接来自同花顺经营分析，金额与占比保留原口径。别名、截断、外文和合并披露无法可靠对应时单列。'+
 '披露期跨度 '+S.years[0]+'–'+S.years.at(-1)+' 年，各家并不连续。页面可能随时间更新。</p></section>'+
 '<section class="panel inset"><h2>哪些主体尚未连上</h2><p>以东方财富企业档案中 '+S.industry+' 条半导体行业记录为起点，按主营和资料补入跨行业伙伴、未上市主体与公共平台。'+S.subjects+' 个角色索引主体中，'+S.linkedSubjects+' 个至少有一项具名交易方披露或客户材料。其中供需双方都在索引中的有 '+S.indexedPairs+' 对，能同时向上和向下追查的有 '+S.indexedBoth+' 个主体。</p><p class="sub">关系只在企业或披露称谓层面成立。部分企业还有非芯片业务。外部供应商保留为边界节点。旧称、集团和工厂可能分别出现。</p></section>'+
 '<section class="panel"><details><summary>尚无具名交易方或客户材料的主体</summary>'+chip(subjects.filter(n=>n.roles.length&&!linked.has(n.id)).map(n=>n.id))+'</details>'+
 (S.unknown.length?'<details><summary>读取不完整的企业 · '+S.unknown.length+'</summary>'+chip(S.unknown)+'</details>':'')+'</section>'+
 '<h2 class="section">初始研究的两轮追问</h2><div class="three">'+notes[1].map((n,i)=>'<section class="panel cardbody"><h3>'+E(n.role)+'</h3><p>'+E(n.reply.finding)+'</p><p class="warn">'+E(n.reply.gap)+'</p><details><summary>第一轮问题</summary>'+E(notes[0][i].reply.gap)+'</details></section>').join('')+'</div>'+
 '<h2 class="section">下载与复核</h2><div class="tags">'+[['entities','主体表'],['relations','关系与原文'],['unresolved','匿名和待核记录'],['gaps','各环节配套缺口']].map(([f,t])=>'<a href="'+f+'.csv" download>'+t+' CSV</a>').join('')+'</div><p class="section sub">'+url(profileURL,'企业档案数据')+'　'+url(sources.other0,'无锡中试平台')+'　'+url(sources.valid0,'北京中试验证')+'</p>'
}
const q=by('q'),box=by('results')
function search(){
 const t=q.value.trim().toLowerCase()
 box.hidden=!t
 if(!t)return
 const choices=roles.map((r,i)=>r.name.toLowerCase().includes(t)?'<a href="#role/'+i+'">'+r.name+'<small>环节 · '+r.ids.length+' 个主体</small></a>':'').filter(Boolean)
 const rows=subjects.filter(n=>(n.name+' '+n.full+' '+(n.code||'')).toLowerCase().includes(t)).sort((a,b)=>Number(b.name===t)-Number(a.name===t)||degree(b.id)-degree(a.id))
 const newNames=[...mentioned].filter(([_,n])=>n.toLowerCase().includes(t)).map(([id,n])=>'<a href="#research/org-'+E(id)+'">'+E(n)+'<small>待核线索</small></a>')
 if(product&&[product.selection.model,product.selection.product,...(product.links||[]).flatMap(l=>[l.from,l.to])].some(x=>x.toLowerCase().includes(t)))choices.unshift(productLink())
 box.innerHTML=[...choices,...(window.FabAtlas?.search(t)||[]),...newNames,...rows.slice(0,35).map(n=>'<a href="#org/'+n.id+'">'+name(n.id)+'<small>'+E(n.full)+'</small></a>')].join('')||'<p class="inset">当前样本中没有找到，试试简称或工序。</p>'
}
q.addEventListener('input',search);q.addEventListener('focus',search)
q.addEventListener('keydown',e=>{if(e.key==='Escape')box.hidden=true;if(e.key==='Enter')box.querySelector('a')?.click()})
document.addEventListener('click',e=>{if(e.target!==q)box.hidden=true})
const observer=new ResizeObserver(draw)
function show(){
 const [view,id]=location.hash.slice(1).split('/')
 const previous=by('fab-atlas')
 const previousCity=previous?.querySelector('.fab-side')?.dataset.city
 const active=view==='product'?'research':view==='role'?'roles':view==='org'||!view?'paths':view
 document.querySelectorAll('nav a').forEach(a=>a.hash==='#'+active?a.setAttribute('aria-current','page'):a.removeAttribute('aria-current'))
 observer.disconnect();activeGraph=null;q.value='';box.hidden=true
 by('main').innerHTML=({__proto__:null,
  product:()=>productView(id),research:()=>research(id),matrix:()=>matrix(id),org:()=>org(id),roles:rolesView,role:()=>role(+id),regions:cities,fabs:()=>window.FabAtlas?.view(id,subjects)||'<p role="alert">未载入晶圆厂资料。请检查本地数据文件。<a href="fab-atlas-2026.png">查看原图</a></p>',gaps
 }[view]||(()=>routeView(id)))()
 if(by('graph')){draw();observer.observe(by('graph'))}
 if(view==='fabs')window.FabAtlas?.loadStudy(show)
 const panel=by('fab-atlas')
 if(panel&&previous){
  const side=panel.querySelector('.fab-side')
  if(side.dataset.city&&side.dataset.city!==previousCity&&matchMedia('(max-width:900px)').matches)side.scrollIntoView()
  else if(window.scrollY>panel.offsetTop)panel.scrollIntoView()
 }else window.scrollTo(0,0)
}
by('stamp').textContent=S.date+'　公开材料 · 可追溯样本'
addEventListener('hashchange',show);show()
})()
