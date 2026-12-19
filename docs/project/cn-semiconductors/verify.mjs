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
