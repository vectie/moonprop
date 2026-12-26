import './build-fabs.mjs'
import assert from 'node:assert/strict'
import {readFileSync} from 'node:fs'
import {runInNewContext} from 'node:vm'

let change, route
const sandbox={
  window:{},location:{},URLSearchParams,
  document:{
    addEventListener(key,fn){if(key==='change')change=fn},
    getElementById(){return {dataset:{route}}}
  }
}
for(const f of ['fab-data.js','fab-view.js']){
  runInNewContext(readFileSync(new URL(f,import.meta.url),'utf8'),sandbox,{filename:f})
}
const {view,search}=sandbox.window.FabAtlas
const render=id=>view(id,[])
const count=html=>(html.match(/class="fab-entry"/g)||[]).length
const national=render()
assert.equal(count(national),76)
assert.match(national,/长三角，27 条，展开区域/)
assert.match(national,/珠三角，16 条，展开区域/)
assert.equal(count(render('yrd')),27)
assert.equal(count(render('prd')),16)
for(const city of sandbox.window.CHIP_FABS.cities){
  const id=city.view+'?city='+city.code
  assert(render(city.view).includes('aria-label="'+city.name+'，'+city.entries.length+' 条"'))
  assert.equal(count(render(id)),city.entries.length)
  assert(search(city.name).some(row=>row.includes('#fabs/'+id+'"')))
}
assert.match(render('prd?size=8'),/中芯深圳/)
assert.match(render('prd?size=12'),/中芯深圳/)
assert.equal(count(render('prd?size=8&status=0&type=0')),1)
assert.equal(count(render('yrd?city=310000&status=3')),3)
assert.match(render('prd?city=440300&size=3'),/深圳 · 0 条.*清除筛选/)
assert.doesNotMatch(render('prd?size=3'),/data-fab="city"/)
assert.equal(count(render('invalid?size=99&city=0')),76)
assert.equal(search('sk海力士').length,2)
route='#fabs/cn?size=8&status=0'
change({target:{dataset:{fab:'city'},value:'440300'}})
assert.equal(sandbox.location.hash,'#fabs/prd?size=8&status=0&city=440300')
assert.match(view('prd',[{name:'英诺赛科',id:'innoscience'}]),/href="#org\/innoscience"/)
console.log('Fab atlas city links, filters, search and empty states verified')

const js=f=>readFileSync(new URL(f,import.meta.url),'utf8')
assert.match(render('review'),/正在加载核实记录/)
runInNewContext(js('fab-study.js'),sandbox)
const study=sandbox.window.CHIP_FAB_RESEARCH
assert(study?.rounds>0)
assert.match(render('review'),/有字段证据/)
assert.match(render('leads'),/增补线索/)
assert.match(render('traces'),/上游 · /)
assert.match(render('traces'),/下游 · /)
const sessions=study.checks.filter(c=>c.learning)
if(sessions.length){
  const diagnostics=render('traces?field=采集器')
  assert.equal(diagnostics,render('traces?field=研究改进'))
  assert.doesNotMatch(diagnostics,/上游 · |fn collect\(|fn decode\(|fn params\(|fn explore\(|fn drive\(/)
  for(const s of sessions){
    if(s.learning.revision)assert(diagnostics.includes(s.learning.revision))
    if(s.learning.route){
      const {route,outcome}=s.learning
      if(s.learning.experiment?.streak)assert(diagnostics.includes('此前连续 '+s.learning.experiment.streak+' 轮无独立新增'))
      const x=s.learning.experiment
      if(x?.files!=null)assert(diagnostics.includes('披露索引 '+x.indexed+' 条，选中 '+x.selected+' 份，取得 '+x.files+' 份原件'))
      if(s.learning.publishers?.length){
        assert(diagnostics.includes('发布机构与入口依据'))
        for(const p of s.learning.publishers){
          assert(diagnostics.includes('>'+p.host+'</a>'))
          assert(diagnostics.includes(p.via.replaceAll('&','&amp;')))
          if(p.requests.length)assert(diagnostics.includes(p.requests[0].replaceAll('&','&amp;')))
        }
        const fromSites=s.learning.publishers.reduce((sum,p)=>sum+p.fields,0)
        if(s.learning.experiment)assert(fromSites<=outcome.newFields.length)
        else assert.equal(fromSites,outcome.newFields.length)
      }
      assert(diagnostics.includes(route+' · 首次补证 '+outcome.newRows.length+' 条 · 新增 '+outcome.newFields.length+' 个字段'))
      if(outcome.host){
        const v=outcome.host
        assert(diagnostics.includes('研究宿主　'+v.decision+' · 生效版本 '+v.active.slice(0,10)))
        if(s.learning.experiment.host.executed)assert(diagnostics.includes('候选版 '+v.candidate.slice(0,10)+' 独有 '+v.added.length+' 个字段，对照版独有 '+v.lost.length+' 个'))
      }
      for(const [r] of outcome.newFields)assert(diagnostics.includes('#fabs/review?row='+r+'"'))
      for(const [r] of s.learning.compared){
        assert(!outcome.newRows.includes(r))
        assert(diagnostics.includes('#fabs/review?row='+r+'"'))
      }
    }
    assert(diagnostics.includes('第 '+s.learning.round+' 轮'))
    for(const r of s.learning.answered)assert(diagnostics.includes('#fabs/review?row='+r+'"'))
    assert.equal(s.rows.length,s.learning.hits.length)
    assert(s.learning.hits.every(n=>n<=s.pages))
    const i=s.rows.findIndex((r,index)=>!s.learning.hits[index]&&!study.facts.some(f=>f.row===r))
    if(i>=0&&s.pages)assert(render('review?row='+s.rows[i]).includes(s.via+' · '+s.term+'　未命中'))
  }
}
assert.doesNotMatch(render('traces?field=无命中'),/页命中/)
for(const field of ['厂址','产线','产能','工艺','进度','差异']){
  const fact=study.facts.find(f=>f.row>=0&&f.field===field)
  assert(fact,field)
  const page=render('review?row='+fact.row)
  assert(page.includes('返回'+fact.city+'地图'))
  assert(page.includes(fact.source.title.replaceAll('&','&amp;')))
  assert(render('review?field='+field).includes(fact.city))
}
const gap=study.checks.flatMap(c=>c.rows).find(r=>!study.facts.some(f=>f.row===r))
if(gap!==undefined)assert.match(render('review?row='+gap),/尚无可归到/)
if(gap!==undefined)assert.match(render('review?field=待补证'),/暂无命中|读取不全|正文归属待核/)
assert.doesNotMatch(render('review?field=厂址'),/本项目变电站位于/)
assert.match(render('review?row=3'),/四川/)
assert.match(render('leads?city=武汉'),/长飞先进/)
assert.match(render('review?row=7'),/#page=/)
// Keep the environmental design and subsequent operating disclosure side
// by side. A project award in the same city stays on the additions page.
const phases=render('review?row=22')
assert.match(phases,/52万片/)
assert.match(phases,/48万片/)
assert.match(phases,/2,000片\/周/)
assert.match(phases,/风险量产/)
assert.match(render('review?row=26'),/长兴路399号/)
assert.match(render('leads?city=宁波'),/荣芯半导体/)
assert.match(render('leads?city=杭州'),/杭州积海/)
assert.match(phases,/https:\/\/gxq\.cq\.gov\.cn\//)
assert.match(render('leads?city=武汉'),/高新四路17号/)
assert.doesNotMatch(render('review?row=20'),/安意法半导体8英寸/)
assert.match(render('traces'),/索引复查/)
console.log('Fab citations, new leads, uncovered rows and query history verified')
