self.addEventListener('fetch', (event) => {
  // Пока просто пропускаем все запросы, этого достаточно для установки
  event.respondWith(fetch(event.request));
});