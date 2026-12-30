#!/bin/sh
# Builds the installable app at the top of this repository from src/index.html.
set -e; cd "$(dirname "$0")"
python3 - <<'PY'
import re,hashlib
s=open('src/index.html').read()
s=s.replace('<html lang="en">','<html lang="en" data-app>').replace('width=device-width,initial-scale=1"','width=device-width,initial-scale=1,viewport-fit=cover"')
s=re.sub(r'<meta name="claude:search"[^>]*>\n','',s)
s,n=re.subn(r'<link rel="stylesheet" href="https://fonts[^>]+>','''<link rel="manifest" href="manifest.webmanifest">
<link rel="apple-touch-icon" href="icon-180.png">
<link rel="icon" href="icon-192.png">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-title" content="Practice">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<style>@font-face{font-family:Fredoka;src:url(fredoka.woff2) format("woff2");font-weight:300 700;font-display:swap}@font-face{font-family:Nunito;src:url(nunito.woff2) format("woff2");font-weight:200 1000;font-display:swap}</style>''',s);assert n==1
open('index.html','w').write(s)
open('manifest.webmanifest','w').write('{"name":"Practice planner","short_name":"Practice","start_url":"./","scope":"./","display":"standalone","background_color":"#79d6ff","theme_color":"#79d6ff","icons":[{"src":"icon-192.png","sizes":"192x192","type":"image/png"},{"src":"icon-512.png","sizes":"512x512","type":"image/png"}]}\n')
v=hashlib.sha1(s.encode()).hexdigest()[:10]
open('sw.js','w').write('''const V='pp-%s',F=['./','index.html','manifest.webmanifest','icon-180.png','icon-192.png','icon-512.png','fredoka.woff2','nunito.woff2'];
addEventListener('install',e=>e.waitUntil(caches.open(V).then(c=>c.addAll(F)).then(()=>skipWaiting())));
addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x.startsWith('pp-')&&x!==V).map(x=>caches.delete(x)))).then(()=>clients.claim())));
addEventListener('fetch',e=>{if(e.request.method==='GET'&&new URL(e.request.url).origin===location.origin)e.respondWith(caches.match(e.request,{ignoreSearch:true}).then(r=>r||fetch(e.request)))});
'''%v)
PY
