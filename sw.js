const cacheName = 'cinema-history-shell-v7';
const root = new URL(self.registration.scope);
const offlinePage = new URL('offline.html', root).href;
const shellAssets = [
  root.href,
  new URL('index.html', root).href,
  offlinePage,
  new URL('cinema.css', root).href,
  ...['museum.css','museum.js','assets/room-0.webp','assets/room-1.webp','assets/room-2.webp'].map(path => new URL(path, root).href),
  new URL('assets/screening-hall.webp', root).href,
  new URL('assets/cinema-objects.webp', root).href,
  new URL('cinema-ui.js', root).href,
  new URL('streak.js', root).href,
  new URL('pwa.js', root).href,
  new URL('manifest.webmanifest', root).href,
  new URL('assets/cinema-history-mark.svg', root).href,
  new URL('assets/cinema-icon-192.png', root).href,
  new URL('assets/cinema-icon-512.png', root).href,
  new URL('assets/cinema-icon-maskable.png', root).href
];
const shellPaths = new Set(shellAssets.map(asset => new URL(asset).pathname));
const appPaths = new Set([root.pathname, new URL('index.html', root).pathname]);

self.addEventListener('install', event => {
  event.waitUntil((async () => {
    const cache = await caches.open(cacheName);
    await cache.addAll(shellAssets);
    await self.skipWaiting();
  })());
});

self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    const keys = await caches.keys();
    await Promise.all(keys
      .filter(key => key.startsWith('cinema-history-') && key !== cacheName)
      .map(key => caches.delete(key)));
    await self.clients.claim();
  })());
});

self.addEventListener('fetch', event => {
  const { request } = event;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== root.origin) return;

  if (request.mode === 'navigate' && appPaths.has(url.pathname)) {
    event.respondWith((async () => {
      try {
        return await fetch(request);
      } catch {
        const cache = await caches.open(cacheName);
        return await cache.match(offlinePage) || Response.error();
      }
    })());
    return;
  }

  // Cache only the public application shell. Authenticated Supabase data,
  // storage objects and third-party API responses are deliberately excluded.
  if (!shellPaths.has(url.pathname)) return;
  event.respondWith((async () => {
    const cache = await caches.open(cacheName);
    try {
      const response = await fetch(request);
      if (response.ok) await cache.put(request, response.clone());
      return response;
    } catch {
      return await cache.match(request, { ignoreSearch: true }) || Response.error();
    }
  })());
});
