import './verify-fabs.mjs'
import fs from 'node:fs'
import assert from 'node:assert/strict'
import {fileURLToPath} from 'node:url'
import {dirname} from 'node:path'
const dir=dirname(fileURLToPath(import.meta.url))
const read=name=>fs.readFileSync(dir+'/'+name,'utf8')
const {nodes,roles,regions,edges,counts,stats:s}=JSON.parse(read('atlas.js').slice('window.CHIP_ATLAS='.length,-2))
const extract=JSON.parse(read('extract.json'))
assert.equal(s.rows,s.masked+s.named+s.unresolved)
assert.equal(s.jobs,s.successful+s.unknown.length)
assert.equal(s.rows,Object.values(counts).reduce((n,c)=>n+c.count,0))
assert.equal(s.rows,extract.records.length)
for(const e of edges){
  assert(nodes[e.from]&&nodes[e.to])
  if(e.reporter){
    assert.equal(e.reporter,e.side==='购'?e.to:e.from)
    assert(!/^(客户|供应商|第.名|公司[A-Z])/.test(e.raw))
  }
}
for(const [file,n] of [['relations',edges.length],['unresolved',s.masked+s.unresolved],['entities',s.labels],['gaps',roles.length]]){
  assert.equal(read(file+'.csv').trimEnd().split(/\r?\n/).length-1,n)
}
assert.equal(regions.length,s.regions)
const reviewed=JSON.parse(read('reviewed.json'))
const journal=JSON.parse(read('research.json'))
const study=journal.product?.study
if(study?.comparison){
  const {observed:{observations:facts},comparison:c}=study
  const table=journal.product.inventory.table
  assert.equal(study.model,journal.product.selection.model)
  assert.equal(c.budgetSource.digest,table.source.digest)
  assert.equal(c.items.length,table.rows.length)
  const supported=new Set(study.routes.trials.filter(t=>t.status==='读取正文').map(t=>t.url+' '+t.digest))
  const fold=s=>s.replace(/\s/g,'').toLowerCase()
  for(const {source:s,field,value} of facts){
    assert(supported.has(s.url+' '+s.digest))
    for(const token of [field,value])assert(fold(s.text).includes(fold(token)))
  }
  for(const [i,m] of c.items.entries()){
    assert.equal(m.index,i)
    assert.equal(m.name,table.rows[i].name)
    assert.equal(m.budget,table.rows[i].count)
    for(const id of m.design)assert.equal(facts[id].kind,'设备计划')
    for(const id of m.actual)assert.equal(facts[id].kind,'设备实装')
  }
  assert.equal(c.equal+c.names+c.quantities+c.unresolved,c.items.length)
  assert.equal(new Set(c.items.flatMap(m=>m.design).concat(c.other)).size,facts.filter(f=>f.kind==='设备计划').length)
  console.log(c.items.length+' budget rows checked against '+facts.length+' cited observations')
}
for(const e of reviewed)assert(journal.notes.some(n=>n.evidence.some(s=>s.url+'#page='+s.page===e.url)),e.url)
const paths=[...read('app.js').matchAll(/^ \['([^']+)','([^']+)','([^']+)','([^']+)',/gm)]
assert(paths.length>=13)
for(const [,title,focus,route,pairs] of paths){
  const ids=route.split(/[>,]/)
  assert(ids.includes(focus),title)
  for(const id of ids)assert(nodes[id],id)
  for(const part of pairs.split(' ')){
    const [a,b]=part.split(':')
    assert(ids.includes(a)&&ids.includes(b)&&[...edges,...reviewed].some(e=>e.from===a&&e.to===b),title+' '+part)
  }
}
const rows=edges.filter(e=>e.time==='2025-12-31'&&e.reporter&&nodes[e.from].roles.length&&nodes[e.to].roles.length)
const both=Object.values(nodes).filter(n=>rows.some(e=>e.to===n.id)&&rows.some(e=>e.from===n.id)).map(n=>n.name)
assert.deepEqual(both.sort(),s.recentBridges.sort())
assert(edges.some(e=>e.from==='002916'&&e.to==='688801'&&e.item.includes('板卡加工')))
assert(edges.some(e=>e.from==='002916'&&e.to==='688362'&&e.item.includes('基板')))
assert(!edges.some(e=>e.from==='688249'&&e.to==='688352'&&!e.reporter))
console.log(paths.length+' paths, '+edges.length+' evidence rows, '+s.rows+' source records verified')
