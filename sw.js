const CACHE='jalsa-v17';
const FILES=['./','index.html','en/','en/index.html','manifest.json','privacy.html','home-bg.js',
 'vendor/paper-shaders/shader-mount.js','vendor/paper-shaders/vertex-shader.js','vendor/paper-shaders/shader-sizing.js','vendor/paper-shaders/shader-utils.js','vendor/paper-shaders/get-shader-color-from-string.js','vendor/paper-shaders/shaders/mesh-gradient.js',
 'icons/icon-192.png','icons/icon-512.png','icons/apple-touch-icon.png','icons/favicon-48.png',
 'fonts/tajawal-arabic-400-normal.woff2','fonts/tajawal-arabic-500-normal.woff2','fonts/tajawal-arabic-700-normal.woff2','fonts/tajawal-arabic-800-normal.woff2','fonts/reem-kufi-arabic-600-normal.woff2','fonts/reem-kufi-arabic-700-normal.woff2','fonts/tajawal-latin-400-normal.woff2','fonts/tajawal-latin-500-normal.woff2','fonts/tajawal-latin-700-normal.woff2','fonts/tajawal-latin-800-normal.woff2','fonts/reem-kufi-latin-600-normal.woff2','fonts/reem-kufi-latin-700-normal.woff2'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES)));self.skipWaiting()});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==CACHE).map(x=>caches.delete(x)))));self.clients.claim()});
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET'||new URL(e.request.url).origin!==self.location.origin)return;
  const isPage=e.request.mode==='navigate'||e.request.url.endsWith('.html')||e.request.url.endsWith('/');
  if(isPage){ // الصفحة: من النت أول عشان التحديثات توصل فوراً، والمخزّن إذا ما فيه نت
    e.respondWith(fetch(e.request).then(r=>{const c=r.clone();caches.open(CACHE).then(x=>x.put(e.request,c));return r})
      .catch(()=>caches.match(e.request,{ignoreSearch:true}).then(r=>r||caches.match('index.html'))));
    return;
  }
  e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(r=>r||fetch(e.request).then(res=>{const c=res.clone();caches.open(CACHE).then(x=>x.put(e.request,c));return res})));
});
