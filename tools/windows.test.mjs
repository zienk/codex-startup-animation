import test from 'node:test';
import assert from 'node:assert/strict';
import {startWindowsView} from '../windows/view.mjs';
test('reject unsupported host before mounting',async()=>{
  await assert.rejects(startWindowsView({supported:false}),/unsupported/i);
});
for(const ready of [true,false]) test('view readiness '+ready,async()=>{
  let disposed=false;
  const host={supported:true,mount:async()=>true,status:async()=>({ready}),dispose:async()=>{disposed=true}};
  const result=startWindowsView(host,1);
  if(ready){const dispose=await result;assert.equal(disposed,false);await dispose();}
  else await assert.rejects(result,/timeout/i);
  assert.equal(disposed,true);
});
