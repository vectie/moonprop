import fs from 'node:fs'
import path from 'node:path'
import assert from 'node:assert/strict'
import {createHash} from 'node:crypto'
import {fileURLToPath} from 'node:url'
import {lanes,roles} from './roles.mjs'
import {additional,filings,sources,regions} from './evidence.mjs'

const root=path.dirname(fileURLToPath(import.meta.url))
const read=f=>JSON.parse(fs.readFileSync(path.join(root,f),'utf8'))
const save=(f,data)=>fs.writeFileSync(path.join(root,f),data)
const {profiles,coverage,records,missing,jobs,total,industry,date,profileURL}=read('extract.json')
const nameKey=s=>s.normalize('NFKC').replaceAll(/\s/g,'')
const otherId=full=>'n'+createHash('sha256').update(nameKey(full)).digest('hex').slice(0,14)
const index=new Map(), nodes={}, edges=[], unresolved=[]
const counts=Object.fromEntries(coverage.map(c=>[c.id,{...c,masked:0,unresolved:0,named:0}]))
const calls=new Set([...coverage.map(c=>c.id),...missing])
assert.equal(calls.size,jobs)
function register(id,node){
  assert(!nodes[id],id)
  const n=nodes[id]={id,roles:[],...node}
  index.set(nameKey(n.full),id)
  return id
}
for (const [id,p] of Object.entries(profiles)) register(id,p)
for(const [id,[name,full,key]] of Object.entries(additional)){
  if(key)assert(sources[key],key)
  register(id,{name,full,url:sources[key]})
}
for (const [i,r] of roles.entries()) for(const id of r.ids){
  assert(nodes[id],id)
  nodes[id].roles.push(i)
}
// Only join an explicit historical name or an unambiguous reporting label.
// Company groups, substrates with similar names and subsidiaries stay separate.
for(const label of ['中芯国际','中微公司','北方华创','华海清科','屹唐股份','拓荆科技','盛合晶微','长电科技','华天科技','通富微电','晶合集成','中科曙光','紫光展锐','中瓷电子','华润微','兆易创新','京东方A','芯原股份','富创精密','华虹集团','卓胜微','江波龙','兆芯','京东方']){
  const z=Object.values(nodes).filter(x=>x.name===label)
  if(z.length===1)index.set(label,z[0].id)
}
index.set('北京兆易创新科技股份有限公司','603986')
index.set('绍兴中芯集成电路制造股份有限公司','688469')
const formal=/[\u3400-\u9fff]{2}.*(?:有限责任公司|有限公司|股份公司|研究所|研究院|大学|精密机械制造厂|供电分公司)$/
const masked=/^(?:第[一二三四五六七八九十0-9]+[名位家]|(?:境外|境内|国内|国外|前五大|主要)?(?:客户|顾客|供应商|厂商|供货商|客戶|经销商|单位|公司|合作方|销售方|客户集团|厂商|企业|终端客户|O?DM客户)[\dA-Za-z一二三四五六七八九十甲乙丙丁戊①②③④⑤]|[A-Z0-9]{1,4}(?:集团|单位|客户|供应商|企业|公司)?$|[甲乙丙丁戊](?:单位|集团|公司)$|.*(?:未披露|未公开|保密|匿名))/
function identity(label,force=false){
  const x=nameKey(label)
  if(index.has(x))return index.get(x)
  if(!force && masked.test(x))return null
  if(!force && (!formal.test(x)||/及其|与.*(?:公司|企业)|合并范围|及下属|关联方|、|客户[一二三四五]|[×某*]/.test(x)))return null
  return register(otherId(label),{name:label.replace(/(股份有限公司|有限责任公司|有限公司)$/,'')||label,full:label})
}
for(const [reporter,time,side,raw,amount,share] of records){
  assert(nodes[reporter]&&counts[reporter])
  const id=identity(raw)
  if(!id||id===reporter){
    const reason=masked.test(nameKey(raw))?'masked':'unresolved'
    counts[reporter][reason]++
    unresolved.push({reporter,time,side,raw,amount,share,reason})
    continue
  }
  counts[reporter].named++
  const [from,to]=side==='销'?[reporter,id]:[id,reporter]
  edges.push({from,to,kind:'披露金额',time,amount,share,reporter,side,raw,url:counts[reporter].url,
    item:'主要交易方表 · 未指定具体产品'})
}
for(const [key,y,from,clients,kind,item] of filings){
  assert(sources[key],key)
  for(const to of clients.split(' '))edges.push({from,to,kind,doc:String(y),item,url:sources[key]})
}
for(const [seller,buyer,kind,time,item,amount,url] of read('cases.json')){
  edges.push({from:identity(seller,true),to:identity(buyer,true),kind,time,item,amount,url})
}
for(const e of edges){
  assert(nodes[e.from]&&nodes[e.to]&&e.from!==e.to,e.from+' '+e.to)
  assert(/^https?:\/\//.test(e.url))
}
for(const [, , ,url,ids] of regions){
  assert(/^https?:\/\//.test(url))
  for(const id of ids)assert(nodes[id],id)
}
for(const id in counts)assert.equal(counts[id].count,counts[id].named+counts[id].masked+counts[id].unresolved)
const pairCount=e=>new Set(e.map(x=>x.from+'>'+x.to)).size
const facts=edges.filter(e=>e.reporter)
const dated=e=>e.kind==='披露金额'||e.kind==='客户'
const links=edges.filter(dated)
const providers=new Set(links.map(e=>e.from)),buyers=new Set(links.map(e=>e.to))
const entityList=Object.values(nodes)
const both=entityList.filter(n=>providers.has(n.id)&&buyers.has(n.id))
const subjectList=entityList.filter(n=>n.roles.length)
const connected=subjectList.filter(n=>providers.has(n.id)||buyers.has(n.id))
const islands=subjectList.filter(n=>!providers.has(n.id)&&!buyers.has(n.id))
const core=links.filter(e=>nodes[e.from].roles.length&&nodes[e.to].roles.length)
const coreBoth=subjectList.filter(n=>core.some(e=>e.from===n.id)&&core.some(e=>e.to===n.id))
const year=core.filter(e=>e.time==='2025-12-31')
const focus=subjectList.filter(n=>year.some(e=>e.from===n.id)&&year.some(e=>e.to===n.id))
const years=[...new Set(facts.map(e=>e.time.slice(0,4)))].sort()
const stats={date,jobs,successful:coverage.length,profileUniverse:total,industry,
  subjects:subjectList.length,regions:regions.length,roles:roles.length,
  rows:records.length,masked:unresolved.filter(e=>e.reason==='masked').length,
  unresolved:unresolved.filter(e=>e.reason!=='masked').length,named:facts.length,
  amountPairs:pairCount(facts),clientPairs:pairCount(links),allPairs:pairCount(edges),
  directSources:new Set(edges.map(e=>e.url)).size,labels:entityList.length,
  indexedPairs:pairCount(core),indexedBoth:coreBoth.length,
  indexedMoneyPairs:pairCount(core.filter(e=>e.reporter)),
  recentIndexedPairs:pairCount(year),recentBridges:focus.map(n=>n.name),
  annualTables:new Set(records.filter(r=>r[1]==='2025-12-31').map(r=>r[0])).size,
  withoutNamedRows:coverage.filter(c=>!counts[c.id].named).length,multi:both.length,linkedSubjects:connected.length,
  connectedRoles:roles.filter(r=>r.ids.some(id=>buyers.has(id)||providers.has(id))).length,
  unknown:missing,years}
assert.equal(stats.named+stats.masked+stats.unresolved,stats.rows)
const notes=[read('round1.json'),read('round2.json')]
const atlas={lanes,roles,nodes,edges,counts,stats,regions,notes,sources,profileURL}
save('atlas.js','window.CHIP_ATLAS='+JSON.stringify(atlas).replaceAll('<','\\u003c')+';\n')
save('summary.json',JSON.stringify(stats,null,2)+'\n')
const csv=(file,rows)=>save(file,'\ufeff'+rows.map(row=>row.map(v=>{
  let s=String(v??'')
  if(/^[=+@-]/.test(s.trimStart()))s="'"+s
  return '"'+s.replaceAll('"','""')+'"'
}).join(',')).join('\n')+'\n')
csv('entities.csv',[
  ['节点ID','称谓','主体或口径','主营线索','代码','注册省份','环节索引','上游主体数','下游主体数','档案或材料'],
  ...entityList.map(n=>[n.id,n.name,n.full,n.business,n.code,n.region,n.roles.map(i=>roles[i].name).join('、'),
    new Set(links.filter(e=>e.to===n.id).map(e=>e.from)).size,
    new Set(links.filter(e=>e.from===n.id).map(e=>e.to)).size,n.url||edges.find(e=>e.from===n.id||e.to===n.id)?.url])])
csv('relations.csv',[
 ['供给方ID','供给方','使用方ID','使用方或验证方','类型','报告期末或公告日期','文件年','金额原文','占比原文','披露方','方向','原始称谓','证据范围','来源'],
 ...edges.map(e=>[e.from,nodes[e.from].full,e.to,nodes[e.to].full,e.kind,e.time,e.doc,e.amount,e.share,nodes[e.reporter]?.name,e.side,e.raw,e.item,e.url])])
csv('unresolved.csv',[
 ['披露方','报告期末','方向','原始称谓','金额原文','占比原文','待核原因','来源'],
 ...unresolved.map(x=>[nodes[x.reporter].name,x.time,x.side,x.raw,x.amount,x.share,x.reason==='masked'?'匿名或代号':'组合披露、简称、外文或截断待核',counts[x.reporter].url])])
csv('gaps.csv',[['环节','要找的上游配合','可能的使用方','索引主体','尚无具名客户或金额边的主体','待查'],
 ...roles.map(r=>[r.name,r.input,r.output,r.ids.map(id=>nodes[id].name).join('、'),islands.filter(x=>r.ids.includes(x.id)).map(n=>n.name).join('、'),lanes[r.lane][2]])])
console.log(stats)
