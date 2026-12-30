self.addEventListener('install',e=>e.waitUntil(self.skipWaiting()));
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('push',e=>{
 let v={};try{v=e.data?.json()||{}}catch{}
 e.waitUntil(self.registration.showNotification('ALEN ELITE',{body:'Ամրագրումներում նոր փոփոխություն կա։ Բացեք ծրագիրը։',tag:'alen-change-'+String(v.version||Date.now()),icon:'./alen-icon.svg',silent:false,data:{url:self.registration.scope}}));
});
self.addEventListener('notificationclick',e=>{e.notification.close();e.waitUntil((async()=>{const list=await self.clients.matchAll({type:'window',includeUncontrolled:true});for(const c of list){if(c.url.startsWith(self.registration.scope)){await c.focus();return}}await self.clients.openWindow(self.registration.scope)})())});