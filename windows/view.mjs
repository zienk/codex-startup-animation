import {setTimeout as delay} from 'node:timers/promises';

export async function startWindowsView(host, attempts=100) {
  if (!host.supported) throw Error('Unsupported window');
  if (!await host.mount()) throw Error('View rejected');
  try {
    for (let n=0; n<attempts; n++) {
      const state=await host.status();
      if (!state || ['failed','timeout'].includes(state.phase)) throw Error('View failed');
      if (state.ready) return ()=>host.dispose();
      await delay(100);
    }
    throw Error('View timeout');
  } catch (error) {
    await host.dispose();
    throw error;
  }
}

export async function waitForWindow(readPages, attempts=60, interval=200) {
  for (let n=0; n<attempts; n++) {
    try {
      const pages=await readPages();
      if (pages.length===1) return pages[0];
    } catch {
      // The listener can open before the first window exists.
    }
    await delay(interval);
  }
  throw Error('No unique Codex window');
}
