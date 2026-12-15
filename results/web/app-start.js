// A stalled engine or main.dart.js download happens before Dart can show
// its own retry screen. Keep a late first frame usable without a reload.
const startup = document.getElementById('startup');
startup?.classList.add('active');
function showRetry() {
  if (!startup) return;
  startup.querySelector('span').textContent = 'Oppstarten tar lengre tid enn vanlig.';
  startup.querySelector('button').hidden = false;
}
startup?.querySelector('button').addEventListener('click', () => location.reload());
const startupTimer = setTimeout(showRetry, 25000);
window.addEventListener('flutter-first-frame', () => {
  clearTimeout(startupTimer);
  startup?.remove();
}, {once: true});

// Retire only the legacy Flutter worker/caches for this application.
let startupContinued = false;
async function retireFlutterCache() {
  if (!('serviceWorker' in navigator)) return;
  const root = new URL('.', document.baseURI);
  const isFlutter = worker => worker && new URL(worker.scriptURL).origin === root.origin &&
    new URL(worker.scriptURL).pathname === root.pathname + 'flutter_service_worker.js';
  const registrations = await navigator.serviceWorker.getRegistrations();
  for (const registration of registrations) {
    if (registration.scope === root.href &&
        [registration.active, registration.waiting, registration.installing].some(isFlutter)) {
      await registration.unregister();
      for (const name of ['flutter-app-cache', 'flutter-temp-cache', 'flutter-app-manifest']) {
        await caches.delete(name);
      }
    }
  }
  if (!startupContinued && isFlutter(navigator.serviceWorker.controller)) {
    const key = 'plotting-worker-retired-v1';
    if (!sessionStorage.getItem(key)) {
      sessionStorage.setItem(key, '1');
      location.reload();
      return;
    }
  }
}
Promise.race([
  retireFlutterCache().catch(() => console.warn('Legacy cache cleanup unavailable')),
  new Promise(resolve => setTimeout(resolve, 3000)),
]).finally(() => {
  startupContinued = true;
  const script = document.createElement('script');
  script.src = 'flutter_bootstrap.js';
  script.async = true;
  script.onerror = showRetry;
  document.body.appendChild(script);
});
