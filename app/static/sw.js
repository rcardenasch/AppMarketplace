/* Chamba PWA - network-first for pages, cache only public static assets. */
const CACHE_NAME = 'chamba-static-v1';
const STATIC_ASSETS = [
  '/static/css/app.css',
  '/static/js/app.js',
  '/static/js/location.js',
  '/static/icons/chamba-192.png',
  '/static/icons/chamba-512.png',
  '/static/offline.html'
];

self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE_NAME).then(cache => cache.addAll(STATIC_ASSETS)).then(() => self.skipWaiting()));
});

self.addEventListener('activate', event => {
  event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key.startsWith('chamba-') && key !== CACHE_NAME).map(key => caches.delete(key)))).then(() => self.clients.claim()));
});

self.addEventListener('message', event => {
  if (event.data === 'SKIP_WAITING') self.skipWaiting();
});

self.addEventListener('fetch', event => {
  const request = event.request;
  const url = new URL(request.url);
  if (request.method !== 'GET' || url.origin !== self.location.origin) return;

  // Never cache authenticated pages, API responses, chats, or payment operations.
  if (request.mode === 'navigate') {
    event.respondWith(fetch(request).catch(() => caches.match('/static/offline.html')));
    return;
  }
  if (url.pathname.startsWith('/api/') || url.pathname.includes('/mensajes') || url.pathname.startsWith('/pagos/')) return;

  if (url.pathname.startsWith('/static/')) {
    // Network-first: el usuario recibe la versión más reciente cuando hay
    // conexión; la copia local sirve como respaldo sin conexión.
    event.respondWith(fetch(request).then(response => {
      if (response && response.ok && response.type === 'basic') {
        const copy = response.clone();
        return caches.open(CACHE_NAME).then(cache => cache.put(request, copy)).then(() => response);
      }
      return response;
    }).catch(() => caches.match(request)));
  }
});

// Web Push: permite mostrar avisos incluso cuando Chamba no está abierta.
self.addEventListener('push', event => {
  let data = {};
  try { data = event.data ? event.data.json() : {}; } catch (_) { data = {body: event.data ? event.data.text() : ''}; }
  const title = data.title || 'Chamba';
  const options = {
    body: data.body || 'Tienes una nueva notificación.',
    icon: '/static/icons/chamba-192.png',
    badge: '/static/icons/chamba-192.png',
    tag: data.tag || 'chamba-chat-' + Date.now(),
    renotify: true,
    data: {url: data.url || '/'}
  };
  event.waitUntil(self.registration.showNotification(title, options));
});

self.addEventListener('notificationclick', event => {
  event.notification.close();
  const target = new URL(event.notification.data && event.notification.data.url || '/', self.location.origin).href;
  event.waitUntil(clients.matchAll({type:'window', includeUncontrolled:true}).then(windowClients => {
    for (const client of windowClients) {
      if (client.url.startsWith(self.location.origin) && 'focus' in client) {
        client.navigate(target);
        return client.focus();
      }
    }
    return clients.openWindow(target);
  }));
});
