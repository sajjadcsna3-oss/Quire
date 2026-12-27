import {test} from 'node:test';
import assert from 'node:assert/strict';
import worker from './worker.mjs';
const env = {FIREBASE_API_KEY:'test-public-config', OPENAI_API_KEY:'test-secret', ALLOWED_UIDS:'allowed-user', AI_RATE_LIMITER:{limit:async()=>({success:true})}};
const valid = {question:'Summarize',pages:[{page:1,text:'A synthetic document.'}]};
function request(body=valid, token=true) { return new Request('https://example.com/ask',{method:'POST',headers:{'Content-Type':'application/json', ...(token?{Authorization:'Bearer test-token'}:{})},body:typeof body==='string'?body:JSON.stringify(body)}); }
async function run(body, overrides={}, provider={status:'completed',output:[{content:[{type:'output_text',text:JSON.stringify({answer:'Synthetic answer',citations:[1,1,99]})}]}]}) {
 const original=globalThis.fetch; const calls=[];
 globalThis.fetch=async (url,options)=>{calls.push({url,options});return url.includes('identitytoolkit')?Response.json({users:[{localId:'allowed-user'}]}):Response.json(provider);};
 try {const response=await worker.fetch(request(body),{...env,...overrides});return {status:response.status,body:await response.json(),calls};} finally {globalThis.fetch=original;}
}
test('missing authorization is rejected before provider call',async()=>{assert.equal((await worker.fetch(request(valid,false),env)).status,401);});
test('missing secret or limiter fails closed',async()=>{assert.equal((await worker.fetch(request(),{...env,OPENAI_API_KEY:''})).status,503);assert.equal((await worker.fetch(request(),{...env,AI_RATE_LIMITER:null})).status,503);});
test('unapproved Firebase users cannot spend credit',async()=>{const r=await run(valid,{ALLOWED_UIDS:''});assert.equal(r.status,403);assert.equal(r.calls.length,1);});
test('rate limit blocks OpenAI',async()=>{const r=await run(valid,{AI_RATE_LIMITER:{limit:async()=>({success:false})}});assert.equal(r.status,429);assert.equal(r.calls.length,1);});
test('invalid JSON and excessive text are rejected',async()=>{assert.equal((await run('{')).status,400);assert.equal((await run({...valid,pages:[{page:1,text:'x'.repeat(180001)}]})).status,400);assert.equal((await run({...valid,pages:[null]})).status,400);});
test('oversized request streams are rejected',async()=>{assert.equal((await run('x'.repeat(1000001))).status,413);});
test('answers contain only distinct supplied page citations',async()=>{const r=await run(valid);assert.equal(r.status,200);assert.deepEqual(r.body,{answer:'Synthetic answer',citations:[1]});assert.ok(!JSON.stringify(r.body).includes(env.OPENAI_API_KEY));const body=JSON.parse(r.calls[1].options.body);assert.equal(body.store,false);assert.equal(body.text.format.strict,true);});
test('incomplete and malformed answers are rejected',async()=>{assert.equal((await run(valid,{}, {status:'incomplete'})).status,502);assert.equal((await run(valid,{}, {status:'completed',output:[]})).status,502);});
test('upstream failures do not leak secrets',async()=>{const original=globalThis.fetch;globalThis.fetch=async()=>{throw Error(env.OPENAI_API_KEY);};try{const result=await worker.fetch(request(),env);assert.equal(result.status,503);assert.ok(!(await result.text()).includes(env.OPENAI_API_KEY));}finally{globalThis.fetch=original;}});

test('existing encrypted secret alias works without exposing its value', async () => {
  const r = await run(valid, {OPENAI_API_KEY: '', Quiere: 'alias-test-secret'});
  assert.equal(r.status, 200);
  assert.equal(r.calls[1].options.headers.Authorization, 'Bearer alias-test-secret');
  assert.ok(!JSON.stringify(r.body).includes('alias-test-secret'));
});
