import fs from 'node:fs'
import assert from 'node:assert/strict'
import {dirname, join} from 'node:path'
import {createHash} from 'node:crypto'

const hash=s=>createHash('sha256').update(s).digest('hex')
const read=path=>JSON.parse(fs.readFileSync(path,'utf8'))

// Reconstruct the paired result from reviewed physical pages. Two different
// filings can still prove the same field, so compare fields after deduplication.
function hostComparison(a,outcome,trials,used){
  const h=a.host,v=outcome.host
  assert.equal(h.engine,a.method.revision)
  assert.equal(h.parent,hash(JSON.stringify(h.current)))
  assert.equal(v.parent,h.parent)
  assert.equal(v.candidate,h.candidate?.revision||'')
  if(h.candidate){
    assert(h.planned&&v.candidate!==h.parent)
    assert.equal(v.candidate,hash(JSON.stringify(h.candidate.program)))
    assert(h.candidate.program.code.join('\n').includes('fn drive('))
  }
  if(h.executed)assert(h.candidate&&h.trial)
  else assert(!h.trial&&h.trialPages.length===0)
  const keys=outcome.newFields.map(([r,f])=>r+':'+f)
  const arm=(stats,pages)=>{
    assert.equal(new Set(pages).size,pages.length)
    for(const p of pages)assert(a.pages.includes(p))
    if(stats){
      assert.equal(stats.returned,pages.length)
      assert(stats.jobs.length<=6&&stats.jobs.every(job=>h.queue.includes(job)))
      assert(stats.indexed>=stats.selected&&stats.selected>=stats.opened&&stats.selected<=10&&stats.returned<=48)
    }
    return new Set(used.filter(f=>pages.includes(f.source.digest+':'+f.source.page))
      .map(f=>f.row+':'+f.field).filter(k=>keys.includes(k)))
  }
  assert.deepEqual(trials.filter(t=>Number.isInteger(t.indexed)),[h.control,...(h.trial?[h.trial]:[])])
  const control=arm(h.control,h.controlPages),trial=arm(h.trial,h.trialPages)
  const unique=[...new Set([...h.controlPages,...h.trialPages])]
  assert.equal(unique.length+trials.filter(t=>t.returned===true).length,a.pages.length)
  const added=[...trial].filter(k=>!control.has(k)),lost=h.executed?[...control].filter(k=>!trial.has(k)):[]
  for(const [name,values] of Object.entries({added,lost,common:[...control].filter(k=>trial.has(k))})){
    assert.deepEqual(v[name].map(([r,f])=>r+':'+f).sort(),values.sort())
  }
  const keep=h.executed&&added.length>lost.length
  assert.equal(v.active,keep?v.candidate:v.parent)
  assert.equal(v.decision,!h.planned?'沿用宿主':!h.executed?'试跑失败':keep?'保留修改':'撤销修改')
  return {control:h.control,trial:h.trial,executed:h.executed}
}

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
    assert(['改进采集器','开发接口','寻找新来源','发现发布机构','改进研究方法'].includes(a.route))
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
  const evolving=a.route==='改进研究方法'
  const attempt=evolving&&trials.find(t=>Number.isInteger(t.indexed))
  let host
  if(evolving){
    assert(Number.isInteger(a.zeroStreak)&&a.zeroStreak>=0)
    if(a.method){
      const m=a.method
      assert(m.verified&&m.language==='MoonBit'&&m.program.code.join('\n').includes('fn explore('))
      assert.equal(m.revision,hash(JSON.stringify(m.program)))
      assert.equal(m.passed,m.program.tests.length)
      assert(history.some(h=>h.accepted&&h.revision===m.revision))
      assert(attempt&&attempt.indexed>=attempt.selected&&attempt.selected>=attempt.opened)
      if(a.host)host=hostComparison(a,outcome,trials,used)
      else assert.equal(attempt.returned+trials.filter(t=>t.returned===true).length,pages)
    }else assert.equal(pages,0)
  }
  const program=collector||a.adapter||a.method
  let publishers
  if(a.route==='发现发布机构'||evolving){
    assert.equal(a.publishers.length,outcome.sources.length)
    const credit=[]
    publishers=a.publishers.map(({host,via,page},i)=>{
      assert.equal(new URL(via).protocol,'https:')
      assert.equal(new URL('https://'+host+'/').host,host)
      const score=outcome.sources[i]
      assert.equal(score.host,host)
      const reads=trials.filter(t=>t.url&&new URL(t.url).hostname===host)
      const forms=reads.filter(t=>t.format&&t.label?.includes('GET'))
      for(const t of forms){
        assert.equal(new URL(t.url).protocol,'https:')
        assert(trials.some(parent=>parent.url===t.parent&&parent.interfaces?.includes(t.url)))
      }
      assert.equal(score.reads,reads.length)
      assert.equal(score.failed,reads.filter(t=>t.failure).length)
      for(const [row,field] of score.newFields){
        assert(used.some(f=>f.row===row&&f.field===field&&new URL(f.source.url).hostname===host))
        credit.push(row+':'+field)
      }
      return {host,via,page,reads:score.reads,failed:score.failed,pages:score.pages,fields:score.newFields.length,
        title:reads.find(t=>t.title)?.title,formats:[...new Set(reads.map(t=>t.format).filter(Boolean))],
        requests:[...new Set(forms.map(t=>t.url))]}
    })
    if(evolving){
      for(const [r,f] of outcome.newFields){
        if(!credit.includes(r+':'+f)){
          assert(used.some(x=>x.row===r&&x.field===f&&!x.source.kind))
          credit.push(r+':'+f)
        }
      }
      assert.equal(publishers.reduce((n,p)=>n+p.pages,0),trials.filter(t=>t.returned===true).length)
    }else{
      assert.equal(publishers.reduce((n,p)=>n+p.pages,0),pages)
      if(pages)assert(collector)
    }
    assert.deepEqual(credit.sort(),outcome.newFields.map(([r,f])=>r+':'+f).sort())
  }
  const resolved=q.rows.filter(r=>facts.some(f=>f.row===r&&f.field!=='差异'))
  const compared=outcome&&resolved.filter(r=>!outcome.newRows.includes(r)).map(r=>{
    const rowFacts=facts.filter(f=>f.row===r&&f.field!=='差异')
    const other=rowFacts.find(f=>!sent.has(f.source.digest+':'+f.source.page))
    return [r,other?.via||'多路共同取证']
  })
  const labels={full:'公告全文',history:'历史公告',issuer:'按发行人查询'}
  check.learning={
    round,expected:task?.expected,publishers,
    experiment:evolving?{host,streak:a.zeroStreak,change:a.change,goal:a.goal,
      indexed:attempt?.indexed,selected:attempt?.selected,files:host?undefined:attempt?.opened,
      prior:a.previousMethod?.slice(0,10)||undefined}:undefined,
    answered:outcome?.newRows??q.rows.filter(row=>used.some(f=>f.row===row&&f.field!=='差异')),
    hits:a.coverage.map(([,n])=>n),gap:a.route?a.diagnosis:task?.gap||a.diagnosis,originals:a.originals,
    route:a.route,outcome,compared,archive:a.archivePages?.length,failed:!!a.adapter?.error||(evolving&&!a.method)||undefined,
    revision:program?.revision?.slice(0,10),passed:program?.passed,
    search:[...new Set((trials||[]).filter(t=>t.query).map(t=>(labels[t.kind]||t.kind||'公告')+' · '+t.query))],
    history:(a.adapter?.history||history||[]).map(({action,accepted,error,gain,recovered,passed,revision,cause})=>({
      action,passed,gain,recovered,cause,status:cause?'':error?(action==='实跑方法'?'执行失败':'测试未通过'):accepted===false?'未采用':
        revision===outcome?.host?.candidate?outcome.host.decision:revision===program?.revision?'采用':'未沿用'
    }))
  }
  return check
}

function verifyMethod(learning,publish,targets){
  const a=learning.inspection
  assert.match(a.session,/^[a-f0-9]{64}$/)
  const dir=join(dirname(publish),'find/origins/collections',a.session)
  const request=read(join(dir,'request.json'))
  assert.deepEqual(request.targetIds,targets)
  const bytes=fs.readFileSync(join(dir,'packet.json'))
  assert.equal(hash(bytes),fs.readFileSync(join(dir,'packet.json.sha256'),'utf8'))
  const packet=JSON.parse(bytes)
  for(const k of ['inspection','trials','history'])assert.deepEqual(packet[k],learning[k])
  assert.deepEqual(read(join(dir,'outcome.json')),learning.outcome)
  if(a.host){
    assert.equal(request.hostTrials,true)
    for(const id of [a.host.parent,a.host.candidate?.revision].filter(Boolean)){
      assert.match(id,/^[a-f0-9]{64}$/)
      const version=join(dirname(publish),'find/origins/hosts/versions',id+'.json')
      assert.equal(hash(fs.readFileSync(version)),id)
    }
  }
  if(a.method){
    assert.match(a.method.revision,/^[a-f0-9]{64}$/)
    const version=join(dirname(publish),'find/origins/methods/versions',a.method.revision+'.json')
    assert.equal(hash(fs.readFileSync(version)),a.method.revision)
  }
}

function verifyPublication(wave,s,publish,reopen){
  const learning=wave.checks.find(c=>c.learning?.inspection?.publishers)?.learning
  const a=learning?.inspection
  assert.equal(a.epoch,wave.day)
  const url=new URL(s.url)
  assert(!url.username&&!url.password&&!url.port)
  const site=a.publishers.find(p=>p.host===url.hostname)
  assert(site&&s.issuer===site.host&&a.pages.includes(s.digest+':'+s.page))
  const trial=learning.trials.find(t=>t.url===s.url&&t.digest===s.digest&&t.returned)
  assert(trial)
  if(!reopen)return
  const root=join(dirname(publish),'find/origins')
  assert.match(a.session,/^[a-f0-9]{64}$/)
  const dir=join(root,'collections',a.session)
  const bytes=fs.readFileSync(join(dir,'packet.json'))
  assert.equal(hash(bytes),fs.readFileSync(join(dir,'packet.json.sha256'),'utf8'))
  const packet=JSON.parse(bytes)
  assert.deepEqual(packet.inspection,a)
  assert.deepEqual(packet.collector,learning.collector)
  assert.deepEqual(packet.trials,learning.trials)
  assert(packet.documents.some(d=>d.url===s.url&&d.digest===s.digest&&
    d.passages.some(x=>x.page===s.page&&x.text.includes(s.text))))
  const key=url.origin+'/'+wave.day+'/'+hash(s.url+' published')
  assert.equal(hash(fs.readFileSync(join(root,'pages',hash(key)))),s.digest)
  const rows=fs.readFileSync(join(dir,'readings',s.digest))
  assert.equal(hash(rows),trial.textDigest)
  const lines=JSON.parse(rows)
  assert(lines.join(' ').includes(s.text),s.url+' published row')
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
        if(publish&&(audit||i>=start)&&c.learning.inspection.route==='改进研究方法'){
          verifyMethod(c.learning,publish,c.query.rows)
        }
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
      if(s.kind==='发布机构原文'){
        verifyPublication(wave,s,publish,publish&&(audit||i>=start))
        continue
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
