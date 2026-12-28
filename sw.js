/* Minimal service worker: lets the site install as an app. Pages always come from the network first, so updates show up right away; the cache is only a fallback when offline. */
const C="piss-shell-v2";
self.addEventListener("install",e=>{ self.skipWaiting(); });
self.addEventListener("activate",e=>{ e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==C).map(k=>caches.delete(k)))).then(()=>self.clients.claim())); });
self.addEventListener("fetch",e=>{ const r=e.request, u=new URL(r.url); if(r.method!=="GET"||u.origin!==location.origin) return;
  e.respondWith(fetch(r,{cache:"no-cache"}).then(res=>{ if(res.ok){ const cp=res.clone(); caches.open(C).then(c=>c.put(r,cp)); } return res; }).catch(()=>caches.match(r).then(x=>x||caches.match("./index.html")))); });
