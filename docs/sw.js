// Service worker généré par _commun/outils/pwa.mjs — ne pas modifier à la main (relancer l'outil).
// Pages : réseau d'abord (contenu toujours à jour), copie hors ligne en secours.
// Fichiers (CSS, JS, images, données) : cache immédiat puis mise à jour en arrière-plan.
const VERSION = 'afc4db5d29';
const CACHE = 'pwa-' + VERSION;
const PRECACHE = ["./","index.html"];
const IGNORER = ["/api/"];
self.addEventListener('install', (e) => {
  e.waitUntil(caches.open(CACHE).then((c) => c.addAll(PRECACHE)).catch(() => null).then(() => self.skipWaiting()));
});
self.addEventListener('activate', (e) => {
  e.waitUntil(caches.keys().then((cles) => Promise.all(cles.filter((k) => k.startsWith('pwa-') && k !== CACHE).map((k) => caches.delete(k)))).then(() => self.clients.claim()));
});
self.addEventListener('fetch', (e) => {
  const req = e.request;
  if (req.method !== 'GET') return;
  const url = new URL(req.url);
  if (url.origin !== location.origin) return;
  if (IGNORER.some((p) => url.pathname.includes(p))) return;
  if (req.mode === 'navigate') {
    e.respondWith(fetch(req).then((r) => {
      if (r.ok) { const copie = r.clone(); caches.open(CACHE).then((c) => c.put(req, copie)); }
      return r;
    }).catch(() => caches.match(req).then((r) => r || caches.match('index.html') || caches.match('./'))));
    return;
  }
  e.respondWith(caches.match(req).then((enCache) => {
    const reseau = fetch(req).then((r) => {
      if (r.ok && r.type === 'basic') { const copie = r.clone(); caches.open(CACHE).then((c) => c.put(req, copie)); }
      return r;
    }).catch(() => enCache);
    return enCache || reseau;
  }));
});
