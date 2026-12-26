import fs from 'node:fs'
import assert from 'node:assert/strict'
import {dirname, join} from 'node:path'
import {createHash} from 'node:crypto'

const hash=s=>createHash('sha256').update(s).digest('hex')
const read=path=>JSON.parse(fs.readFileSync(path,'utf8'))

// Match the same ordered city / product rows MoonTown read. A split phase or
// regrouped city must be reconciled before its old citations can be reused.
function projectDocuments(source){
  const dir=join(dirname(source),'find/origins/packets')
  const docs=new Map()
  for(const key of fs.readdirSync(dir)){
    if(!/^[0-9a-f]{64}$/.test(key))continue
    const path=join(dir,key)
    if(!fs.existsSync(path+'.sha256'))continue
    const bytes=fs.readFileSync(path)
    if(hash(bytes)!==fs.readFileSync(path+'.sha256','utf8'))continue
    for(const d of JSON.parse(bytes).documents||[]){
      for(const s of d.passages||[]){
        const id=[d.url,d.digest,s.page].join('|')
        if(!docs.has(id))docs.set(id,[])
        docs.get(id).push(s.text)
      }
    }
  }
  return docs
}

export function fabStudy(data, path, publish, audit=false) {
  const prior=fs.existsSync(path)?read(path):null
  const journal=publish?read(publish):prior
  if(!journal)return null
  const seeds=data.cities.flatMap(c=>c.entries.map(e=>({...e,city:c.name})))
    .map(({city,name,sizes,product,status},row)=>({row,city,name,sizes,product,status}))
  assert.equal(hash(JSON.stringify(seeds)),journal.atlas,'Wafer rows changed')
  assert(journal.waves.length)
  const start=prior?.waves.length||0
  let projects
  if(publish&&prior)assert.deepEqual(journal.waves.slice(0,start),prior.waves,'Different research histories')
  const pages=new Map()
  const fields=['厂址','产线','产能','工艺','进度','差异']
  for(const [i,wave] of journal.waves.entries()){
    assert.match(wave.day,/^\d{4}-\d{2}-\d{2}$/)
    assert(wave.checks.length)
    const files=new Set(wave.checks.flatMap(c=>c.documents))
    if(!i)assert.deepEqual(wave.checks.flatMap(c=>c.query.rows).sort((a,b)=>a-b),seeds.map(s=>s.row))
    for(const c of wave.checks){
      for(const id of c.query.rows)assert(seeds[id])
      assert(c.failures>=0&&c.pages>=0)
    }
    for(const f of [...wave.facts,...wave.leads]){
      const s=f.source
      assert(files.has(s.digest)&&s.text.length&&s.page>0)
      assert.match(s.digest,/^[0-9a-f]{64}$/)
      const url=new URL(s.url)
      assert.equal(url.protocol,'https:')
      if('term' in f)assert(s.text.includes(f.term))
      else {
        assert(fields.includes(f.field)&&f.site&&f.scope)
        assert(f.row===-1||seeds[f.row]?.city===f.city)
        if(f.scope==='量产')assert(!/风险量产|计划投产|预计投产/.test(s.text))
      }
      if(s.kind){
        assert(['环评','环保验收','排污许可'].includes(s.kind)&&url.hostname.endsWith('.gov.cn'))
        if(publish&&(audit||i>=start)){
          projects??=projectDocuments(publish)
          const excerpts=projects.get([s.url,s.digest,s.page].join('|'))
          assert(excerpts?.some(text=>text.includes(s.text)),s.url+' project window')
        }
        continue
      }
      assert(['static.cninfo.com.cn','pdf.dfcfw.com'].includes(url.hostname))
      if(!publish||(!audit&&i<start))continue
      // Verify each published excerpt against the physical page, never an
      // index snippet. Existing journal rounds need no local cache on resume.
      if(!pages.has(s.url)){
        const raw=fs.readFileSync(join(dirname(publish),'find/disclosures',hash(s.url)),'utf8')
        assert.equal(hash(raw),s.digest)
        pages.set(s.url,{digest:s.digest,blocks:raw.split('\f')})
      }
      const file=pages.get(s.url)
      assert(file.digest===s.digest&&file.blocks[s.page-1]?.replaceAll('\n','').includes(s.text),s.url+' p'+s.page)
    }
  }
  if(publish&&!audit){
    fs.writeFileSync(path+'.part',JSON.stringify(journal,null,2)+'\n')
    fs.renameSync(path+'.part',path)
  }
  const checks=journal.waves.flatMap(w=>w.checks)
  const facts=journal.waves.flatMap(w=>w.facts)
  console.log(journal.waves.length+' rounds, '+facts.length+' excerpts, '+pages.size+' source texts reopened')
  return {
    day:journal.waves.at(-1).day,rounds:journal.waves.length,
    files:new Set(checks.flatMap(c=>c.documents)).size,
    checks:checks.map(({query:q,pages,failures})=>({via:q.via,term:q.form,rows:q.rows,pages,failures})),
    facts:facts.map(({source:s,...rest})=>({...rest,source:{issuer:s.issuer,date:s.date,title:s.title,url:s.url,page:s.page,text:s.text,kind:s.kind}}))
  }
}
