import fs from 'node:fs'
import assert from 'node:assert/strict'
import {dirname, join} from 'node:path'
import {createHash} from 'node:crypto'

const hash=s=>createHash('sha256').update(s).digest('hex')
const read=path=>JSON.parse(fs.readFileSync(path,'utf8'))

// Keep source code and diagnostics in the journal. Only the review summary
// travels to the map. A selector hit does not establish a plant fact.
function checkView({query:q,pages,failures,learning},round,facts,known){
  const check={via:q.via,term:q.form,rows:q.rows,pages,failures}
  if(!learning)return check
  const {inspection:a,task,collector,history,trials,outcome}=learning
  assert.equal(a.coverage.length,q.rows.length)
  // The same filing can be served under multiple disclosure IDs. MoonTown
  // reviews each (digest, physical page) once, regardless of URL.
  const sent=new Set(a.pages)
  assert.equal(sent.size,pages)
  if(collector){
    assert(collector.verified&&collector.language==='MoonBit')
    assert.equal(collector.passed,collector.program.tests.length)
    assert.equal(collector.revision,hash(JSON.stringify(collector.program)))
  }else if(!a.route||a.route==='改进采集器')assert.equal(pages,0)
  const used=facts.filter(f=>sent.has(f.source.digest+':'+f.source.page))
  if(a.route){
    assert(['改进采集器','开发接口','寻找新来源'].includes(a.route))
    assert.equal(outcome.route,a.route)
    assert.equal(new Set(outcome.newFields.map(([r,f])=>r+':'+f)).size,outcome.newFields.length)
    for(const [row,field] of outcome.newFields){
      assert(row>=0&&field!=='差异'&&!known.has(row+':'+field))
      assert(used.some(f=>f.row===row&&f.field===field))
      assert(!facts.some(f=>f.row===row&&f.field===field&&!sent.has(f.source.digest+':'+f.source.page)))
    }
    assert.deepEqual([...new Set(outcome.newFields.map(([r])=>r).filter(r=>q.rows.includes(r)))].sort(),[...outcome.newRows].sort())
    if(a.adapter?.program){
      assert.equal(a.route,'开发接口')
      assert.equal(a.adapter.passed,a.adapter.program.tests.length)
      assert.equal(a.adapter.revision,hash(JSON.stringify(a.adapter.program)))
    }else if(a.route==='开发接口')assert.equal(pages,0)
  }
  const program=collector||a.adapter
  const resolved=q.rows.filter(r=>facts.some(f=>f.row===r&&f.field!=='差异'))
  const compared=outcome&&resolved.filter(r=>!outcome.newRows.includes(r)).map(r=>{
    const rowFacts=facts.filter(f=>f.row===r&&f.field!=='差异')
    const other=rowFacts.find(f=>!sent.has(f.source.digest+':'+f.source.page))
    return [r,other?.via||'多路共同取证']
  })
  const labels={full:'公告全文',history:'历史公告',issuer:'按发行人查询'}
  check.learning={
    round,expected:task?.expected,
    answered:outcome?.newRows??q.rows.filter(row=>used.some(f=>f.row===row&&f.field!=='差异')),
    hits:a.coverage.map(([,n])=>n),gap:a.route?a.diagnosis:task?.gap||a.diagnosis,originals:a.originals,
    route:a.route,outcome,compared,archive:a.archivePages?.length,failed:!!a.adapter?.error||undefined,
    revision:program?.revision?.slice(0,10),passed:program?.passed,
    search:[...new Set((trials||[]).filter(t=>t.query).map(t=>(labels[t.kind]||t.kind||'公告')+' · '+t.query))],
    history:(a.adapter?.history||history||[]).map(({action,accepted,error,gain,recovered,passed,revision})=>({
      action,passed,gain,recovered,status:error?'测试未通过':accepted===false?'未采用':
        revision===program?.revision?'采用':'未沿用'
    }))
  }
  return check
}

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
  const unanswered=new Set(seeds.map(s=>s.row))
  for(const [i,wave] of journal.waves.entries()){
    assert.match(wave.day,/^\d{4}-\d{2}-\d{2}$/)
    assert(wave.checks.length)
    const files=new Set(wave.checks.flatMap(c=>c.documents))
    if(!i)assert.deepEqual(wave.checks.flatMap(c=>c.query.rows).sort((a,b)=>a-b),seeds.map(s=>s.row))
    for(const c of wave.checks){
      for(const id of c.query.rows)assert(seeds[id])
      assert(c.failures>=0&&c.pages>=0)
      if(c.query.form==='批量查证'){
        assert(c.learning)
        assert.deepEqual(c.query.rows,[...unanswered])
        assert.deepEqual(c.query.terms,c.query.rows.map(id=>seeds[id].name))
      }
    }
    for(const f of wave.facts)if(f.field!=='差异')unanswered.delete(f.row)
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
        assert(['环评','环保验收','排污许可','政府公开'].includes(s.kind)&&url.hostname.endsWith('.gov.cn'))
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
  const checks=journal.waves.flatMap(w=>w.checks)
  const known=new Set()
  const summary=journal.waves.flatMap((w,i)=>{
    const results=w.checks.map(c=>checkView(c,i+1,w.facts,known))
    for(const f of w.facts)known.add(f.row+':'+f.field)
    return results
  })
  if(publish&&!audit){
    fs.writeFileSync(path+'.part',JSON.stringify(journal,null,2)+'\n')
    fs.renameSync(path+'.part',path)
  }
  const facts=journal.waves.flatMap(w=>w.facts)
  console.log(journal.waves.length+' rounds, '+facts.length+' excerpts, '+pages.size+' source texts reopened')
  return {
    day:journal.waves.at(-1).day,rounds:journal.waves.length,
    files:new Set(checks.flatMap(c=>c.documents)).size,
    checks:summary,
    facts:facts.map(({source:s,...rest})=>({...rest,source:{issuer:s.issuer,date:s.date,title:s.title,url:s.url,page:s.page,text:s.text,kind:s.kind}}))
  }
}
