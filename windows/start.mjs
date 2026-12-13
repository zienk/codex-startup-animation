import {buildInjection} from '../extension/payload.mjs';
import {connect,localSocket,pageTarget} from '../extension/cdp.mjs';
import {startWindowsView} from './view.mjs';
import {setTimeout as delay} from 'node:timers/promises';
import {fileURLToPath} from 'node:url';

const port=Number(process.argv[2]);
const root=fileURLToPath(new URL('../',import.meta.url));
const source=await buildInjection(root);
let client;
try {
  for(let n=0;n<60;n++){
    const response=await fetch('http://127.0.0.1:'+port+'/json/list',{
      redirect:'error', signal:AbortSignal.timeout(1500)
    });
    const pages=(await response.json()).filter(pageTarget);
    if(pages.length===1){
      client=await connect(localSocket(pages[0].webSocketDebuggerUrl,port));
      break;
    }
    await delay(200);
  }
  if(!client) throw Error('No unique Codex window');
  async function render(expression){
    const reply=await client.call('Runtime.evaluate',{expression,returnByValue:true,awaitPromise:true});
    if(reply.exceptionDetails) throw Error('Renderer unavailable');
    return reply.result.value;
  }
  await startWindowsView({
    supported:await render("location.protocol==='app:' && location.hostname==='-' && location.pathname==='/index.html' && window===top"),
    mount:async()=> (await render(source))?.installed,
    status:()=>render('window.__aemeathExtension?.status()'),
    dispose:()=>render('window.__aemeathExtension?.dispose()')
  });
  console.log('Animation ready');
} finally {
  client?.close();
}
