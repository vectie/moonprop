// Run with --write and a directory of cached DataV responses to rebuild the
// three backdrops. A normal run verifies the published layer entirely offline.
import fs from 'node:fs'
import {execFileSync} from 'node:child_process'
import {fabStudy} from './fab-research.mjs'
import {createHash} from 'node:crypto'
import {fileURLToPath} from 'node:url'
import assert from 'node:assert/strict'
import {join} from 'node:path'
const root=fileURLToPath(new URL('../../../',import.meta.url))
const app=join(root,'public/semiconductors')
const folder=join(root,'raw/domains/industry/cn-wafer-fabs/v1')
const read=name=>fs.readFileSync(join(folder,name),'utf8')
const digest=b=>createHash('sha256').update(b).digest('hex')
const raw=read('data.json'),data=JSON.parse(raw)
const source=JSON.parse(read('provenance.json')),manifest=JSON.parse(read('manifest.json'))
const audit=process.argv[2]==='--audit'
const publish=process.argv[2]==='--publish'||audit?process.argv[3]:null
if(audit||process.argv[2]==='--publish')assert(publish,'Provide the MoonTown journal path')
const write=process.argv[2]==='--write'||(!!publish&&!audit),cache=publish?null:process.argv[3]
const emit=(name,text)=>write?fs.writeFileSync(join(app,name),text):assert.ok(fs.readFileSync(join(app,name),'utf8')===text,'Rebuild '+name)
const schema=JSON.parse(fs.readFileSync(join(root,manifest.schema_path),'utf8'))
for(const key of ['categories','states'])assert.deepEqual(data[key],schema.properties[key].const)
const registry=JSON.parse(fs.readFileSync(join(root,'state/datasets.json'),'utf8'))
const record=registry.datasets.find(d=>d.id===manifest.dataset_id)
assert.equal(record.version,manifest.version)
assert.equal(join(root,record.manifest),join(folder,'manifest.json'))
assert.equal(digest(raw),manifest.sha256)
assert.equal(digest(fs.readFileSync(join(root,source.original))),source.sha256)
const rows=data.cities.flatMap(c=>c.entries)
assert.deepEqual(manifest.entity_counts,{cities:new Set(data.cities.map(c=>c.code)).size,entries:rows.length})
assert.equal(data.cities.length,manifest.entity_counts.cities)
assert.equal(data.source,source.source)
for(const row of rows){
  assert(row.name&&row.product&&data.categories.includes(row.category)&&data.states.includes(row.status))
  assert(row.sizes.every(v=>Number.isInteger(v)&&v>0))
  assert(row.sizes.length||row.product==='关联企业')
}
const rad=Math.PI/180, n=(Math.sin(25*rad)+Math.sin(47*rad))/2
const rho=y=>Math.sqrt(1+Math.sin(25*rad)*Math.sin(47*rad)-2*n*Math.sin(y*rad))/n
const frames={
 cn:{center:[105,35],scale:806,offset:[361,299],sources:['100000_full']},
 yrd:{center:[119.5,31.05],scale:4480,offset:[400,280],sources:['320000_full','330000_full','340000_full','100000_full']},
 prd:{center:[113.7,22.73],scale:22600,offset:[400,280],sources:['440000_full','100000_full']}
}
function project([lon,lat],view){
  const {center:[x,y],scale,offset}=frames[view]
  const theta=n*(lon-x)*rad
  return [offset[0]+scale*rho(lat)*Math.sin(theta),offset[1]+scale*(rho(lat)*Math.cos(theta)-rho(y))]
}
const round=xy=>xy.map(Math.round)
const places=data.cities.map(c=>{
  assert(schema.properties.cities.items.properties.cluster.enum.includes(c.cluster))
  const view=({'长三角':'yrd','珠三角':'prd'})[c.cluster]||'cn'
  const point=round(project(c.center,view))
  assert(point[0]>0&&point[0]<800&&point[1]>0&&point[1]<560)
  return {...c,view,point}
})
const study=fabStudy(data,join(root,'docs/project/cn-semiconductors/fab-research.json'),publish,audit)
const research='window.CHIP_FAB_RESEARCH='+JSON.stringify(study).replaceAll('<','\\u003c')+';\n'
emit('fab-study.js',research)
emit('fab-data.js','window.CHIP_FABS='+JSON.stringify({...data,cities:places,study:digest(research).slice(0,9)}).replaceAll('<','\\u003c')+';\n')
if(write&&cache){
  const responses=new Map()
  function features(key){
    if(!responses.has(key)){
      const ref=source.files.find(f=>f.url.endsWith('/'+key+'.json'))
      const bytes=fs.readFileSync(join(cache,key+'.json'))
      assert.equal(digest(bytes),ref.sha256,key)
      responses.set(key,JSON.parse(bytes).features)
    }
    return responses.get(key)
  }
  function line(points){
    return 'M'+points.map(a=>a.map(x=>Math.round(x*10)/10).join(',')).join(' ')
  }
  function land(view,transform,keys){
    return keys.flatMap(key=>features(key).map(({properties:p,geometry:g})=>{
      if(key==='100000_full'&&view!=='cn'&&!['上海市','香港特别行政区','澳门特别行政区'].includes(p.name))return ''
      const pths=g.type==='Polygon'?[g.coordinates]:g.coordinates
      const d=pths.flatMap(polygon=>polygon.map(ring=>{
        const pts=ring.map(transform)
        if(pts.every(([x])=>x<0)||pts.every(([x])=>x>800)||pts.every(([,y])=>y<0)||pts.every(([,y])=>y>560))return ''
        const simple=pts.filter(([x,y],i)=>!i||Math.hypot(x-pts[i-1][0],y-pts[i-1][1])>.08)
        return simple.length>2?line(simple)+'Z':''
      })).join('')
      const hasCity=data.cities.some(c=>p.name===c.name+'市'||(view==='cn'&&String(p.adcode).slice(0,2)===String(c.code).slice(0,2)))
      return d?'<path fill="'+(hasCity?'#21536a':'#15394d')+'" d="'+d+'"/>':''
    })).join('\n')
  }
  for(const [view,{sources}] of Object.entries(frames)){
    const point=xy=>project(xy,view)
    const grid=[]
    const step={cn:5,yrd:1,prd:.25}[view]
    const [x,y]=frames[view].center
    for(let k=-9;k<=9;k++){
      const seq=Array.from({length:41},(_,i)=>(i-20)*step/2)
      grid.push(line(seq.map(t=>point([x+t,y+k*step]))),line(seq.map(t=>point([x+k*step,y+t]))))
    }
    const inset=view==='cn'?'<svg x="23" y="404" width="92" height="133" viewBox="0 0 92 133" overflow="hidden"><rect width="92" height="133" fill="#0a2434"/>'+land('cn',([x,y])=>[(x-105)*6,(24-y)*6.1],sources)+'<rect x=".5" y=".5" width="91" height="132" fill="none"/></svg>':''
    const svg='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 800 560"><path fill="none" stroke="#1c3848" stroke-width=".55" d="'+grid.join('')+'"/><g fill-rule="evenodd" stroke="#497786" stroke-linejoin="round" stroke-width=".65">'+land(view,point,sources)+inset+'</g></svg>\n'
    emit('fab-'+view+'.svg',svg)
  }
}
for(const key of Object.keys(frames)){
  const svg=fs.readFileSync(join(app,'fab-'+key+'.svg'),'utf8')
  assert(svg.includes('viewBox="0 0 800 560"')&&!/NaN|undefined|<script/.test(svg))
}
// Keep the live preview from mixing a cached router with a newer navigation bar.
const index=fs.readFileSync(join(app,'index.html'),'utf8')
emit('index.html',index.replace(/"(app\.js|style\.css|fab-\w+\.js)(?:\?v=\w+)?"/g,(_,file)=>
  '"'+file+'?v='+digest(fs.readFileSync(join(app,file))).slice(0,9)+'"'))
if(publish&&!audit)execFileSync('moon',['run','tools/datasets','--target','js','--','chronicle','sync-app'],{cwd:root,stdio:'inherit'})
console.log(places.length+' cities, '+rows.length+' entries verified')
