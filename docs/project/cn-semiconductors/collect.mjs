// Create a compact, reusable extract. Discard natural-person fields and street addresses.
import fs from 'node:fs'
import path from 'node:path'
import {fileURLToPath} from 'node:url'
import {roles} from './roles.mjs'
const dir = path.dirname(fileURLToPath(import.meta.url))
const read = p => JSON.parse(fs.readFileSync(p, 'utf8'))
const root = process.argv[2]
if(!root) throw Error('node collect.mjs /absolute/path/to/working-directory')
const plans = [1,2,3,4].flatMap(i=>read(path.join(dir,'plan'+i+'.json')))
const coverage = [], records = []
let companies
for (let i=1; i<=4; i++){
  const pages=path.join(root,'set'+i,'pages')
  if(!fs.existsSync(pages))continue
  const manifest=path.join(root,'set'+i,'latest.json')
  const checks=fs.existsSync(manifest)?read(manifest).checks:null
  const files=checks?checks.filter(c=>c.version).map(c=>c.version+'.json'):fs.readdirSync(pages).filter(f=>f.endsWith('.json'))
  for (const file of files){
    const p=read(path.join(pages,file))
    if(p.truncated||p.gaps.length)throw Error(file)
    if(p.source.id==='cn-firms'){companies=p;continue}
    if(p.source.id!=='cn-chain')continue
    coverage.push({id:p.input,count:p.rows.length,url:p.url,checked:p.retrieved_ms,version:file.slice(0,-5)})
    for(const r of p.rows){
      if(!['销售给客户','向供应商采购'].includes(r.交易方向)||p.input!==r.股票代码)throw Error(p.input)
      records.push([p.input,r.报告期,r.交易方向==='销售给客户'?'销':'购',r.披露称谓,r['金额原文（元）'],r.占比原文])
    }
  }
}
const codes = new Set(plans.filter(x=>x.id==='cn-chain').map(x=>x.query))
const known = new Set(coverage.map(c=>c.id))
const missing=[...codes].filter(s=>!known.has(s))
const business=read(path.join(root,'profiles.json')).result
if(business.pages!==1 || business.data.length!==business.count || !companies)throw Error('Incomplete company register')
const universe=new Map(companies.rows.map(f=>[f.证券代码,f]))
const names=new Set(records.map(r=>r[3]))
const norm=s=>s.normalize('NFKC').replaceAll(/\s/g,'')
const subjects=new Set([...codes,...roles.flatMap(t=>t.ids)])
const profiles={}
for(const x of business.data){
  const id=x.SECUCODE.slice(0,6), r=universe.get(x.SECUCODE)
  if(!r||!(subjects.has(id)||names.has(norm(r.企业))||names.has(r.企业)))continue
  if(norm(r.企业)!==norm(x.ORG_NAME))throw Error('Company mismatch '+id)
  profiles[id]={name:x.SECURITY_NAME_ABBR,full:r.企业,region:r.省份||'',code:r.证券代码,
    business:x.MAIN_BUSINESS?.slice(0,135)||'',sector:r.行业,
    url:'https://emweb.securities.eastmoney.com/PC_HSF10/CompanySurvey/Index?type=web&code='+x.SECUCODE.slice(-2)+id}
}
const snapshot={date:new Date(Number(companies.retrieved_ms)+28800000).toISOString().slice(0,10),
 total:universe.size,industry:companies.rows.filter(f=>f.行业?.includes('-半导体-')).length,
 jobs:codes.size,missing,profiles,coverage,records,profileURL:fs.readFileSync(path.join(dir,'profile-url'),'utf8').trim()}
fs.writeFileSync(path.join(dir,'extract.json'),JSON.stringify(snapshot))
console.log('profiles',Object.keys(profiles).length,'sources',coverage.length,'rows',records.length,'remaining',missing.length)
