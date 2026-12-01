// Commander Life at its OLD address (alpacaqr.com/commander): installed copies update to the "we moved" screen (index.html),
// which sends people to alpacasoft.cl/commander. app.html keeps the last full app here for anyone who opens it offline.
const VERSION = 'new address';
const BUILD = 83;
const CACHE = 'commander-life-moved-b' + BUILD;
const DOOM_CACHE = 'commander-doom-v4';   // bump this name whenever the doom/ files change
const FILES = [
  './',
  './index.html',
  './app.html',
  './manifest.json',
  './icons/icon-192.png',
  './icons/icon-512.png',
  './icons/icon-maskable-512.png',
  './icons/apple-touch-icon.png'
];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(FILES)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', e => {
  e.waitUntil(
    caches.keys()
      .then(keys => Promise.all(keys.filter(k => (k.startsWith('commander-life-') && k !== CACHE) || (k.startsWith('commander-doom-') && k !== DOOM_CACHE)).map(k => caches.delete(k))))
      .then(() => self.clients.claim())
  );
});

// The page asks which version this worker holds (shown in the settings footer, with a note when a newer one is ready)
self.addEventListener('message', e => {
  if (e.data && e.data.type === 'version' && e.ports && e.ports[0]) e.ports[0].postMessage({ version: VERSION });
});

// Cache first (instant + offline), refresh the cache in the background for next time.
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  // The hidden Doom files are big: keep them in their own cache (survives app updates) and never re-download them.
  if (new URL(e.request.url).pathname.includes('/doom/')) {
    e.respondWith(caches.open(DOOM_CACHE).then(c => c.match(e.request).then(hit => hit || fetch(e.request).then(res => { if (res && res.ok && !/text\/html/i.test(res.headers.get('content-type') || '')) c.put(e.request, res.clone()); return res; }))));
    return;
  }
  e.respondWith(
    caches.match(e.request, { ignoreSearch: true }).then(cached => {
      const refresh = fetch(e.request).then(res => {
        if (res && res.ok && new URL(e.request.url).origin === location.origin) {
          const copy = res.clone();
          caches.open(CACHE).then(c => c.put(e.request, copy));
        }
        return res;
      }).catch(() => cached);
      return cached || refresh;
    })
  );
});
