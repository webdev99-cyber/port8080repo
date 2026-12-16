const CACHE = 'puppet-master-light-v4';
const FILES = ['./index.html', './puppet-master-light.html', './puppet-master-light.css', './puppet-master-light.js', './puppet-master-light.webmanifest', './puppet-master-light.svg', './puppet-master-light-192.png', './puppet-master-light-512.png', './puppet-master-logo.png'];
self.addEventListener('install', (event) => event.waitUntil(caches.open(CACHE).then(cache => cache.addAll(FILES))));
self.addEventListener('activate', (event) => event.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(key => key !== CACHE).map(key => caches.delete(key))))));
self.addEventListener('fetch', (event) => { if (event.request.method === 'GET' && new URL(event.request.url).origin === location.origin) event.respondWith(caches.match(event.request).then(cached => cached || fetch(event.request))); });
