const release = /* RELEASE */ null;
const prefix = `agrocarajas:${self.registration.scope}:`;
const cacheName = prefix + release.version;
const shell = new URL('index.html', self.registration.scope).href;
const files = new Set(release.assets.map(path => new URL(path, self.registration.scope).href));

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    try {
      await cache.addAll([...files].map(url => new Request(url, {cache: 'reload'})));
    } catch (error) {
      await caches.delete(cacheName);
      throw error;
    }
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    for (const name of await caches.keys()) {
      if (name.startsWith(prefix) && name !== cacheName) await caches.delete(name);
    }
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (!url.href.startsWith(self.registration.scope)) return;
  const relativePath = url.href.slice(self.registration.scope.length);
  if (relativePath === 'api' || relativePath.startsWith('api/')) return;

  const asset = request.mode === 'navigate' ? shell : url.origin + url.pathname;
  if (!files.has(asset)) return;
  event.respondWith(caches.open(cacheName).then(async cache =>
    (await cache.match(asset)) ?? fetch(request)
  ));
});
