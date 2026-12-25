# Примеры для расширений

Готовые рецепты для копирования. Каждый рассчитан на созданный проект с панелью (`sora-ext scaffold … --template panel`). Установкой, настройками и разрешениями управляет приложение, фоновые задачи работают через его защищённый поток RunWorker. Перед установкой проверяйте рецепты панелей через `sora-ext serve`.

## 1. Обновление по настройке

Прочитайте интервал из настроек, ограничьте его и перезапустите таймер:

```js
let timer = null;
async function arm() {
  const s = await window.soraExt.call('getSettings');
  const secs = Math.min(60, Math.max(1, s.refresh_seconds | 0 || 5));
  clearInterval(timer);
  timer = setInterval(load, secs * 1000);
}
```

В созданном `panel.html` это уже сделано, смотрите его как образец.

## 2. Уведомление при обрыве VPN

```js
window.soraExt.onEvent(async (kind) => {
  if (kind === 'session.disconnected') {
    try {
      await window.soraExt.call('notify', {
        title: 'VPN disconnected',
        body: 'The session dropped. Tap to reconnect.',
      });
    } catch (e) {
      if (e.code === 'permission-denied') {
        console.warn('add "notifications" to permissions');
      }
    }
  }
});
```

Нужно разрешение `notifications`. Проверка без приложения:

```sh
curl -X POST http://127.0.0.1:8378/__soraext__/event -d '{"kind":"session.disconnected"}'
```

## 3. Форма настроек без вёрстки

Опишите настройки, а приложение их покажет:

```json
"settings_schema": {
  "type": "object",
  "properties": {
    "endpoint": {"type": "string", "minLength": 8, "default": "https://api.example.com"},
    "retries": {"type": "integer", "minimum": 0, "maximum": 10, "default": 3},
    "verbose": {"type": "boolean", "default": false}
  }
}
```

Читайте через `getSettings`, записывайте через `setSettings`. Неверные значения отклоняются. Не полагайтесь только на форму: значения проверяет приложение.

## 4. Обработка ошибок в одном месте

Имитация и настоящее приложение отклоняют вызовы одинаково. Соберите обработку вместе:

```js
async function api(method, args) {
  try {
    return await window.soraExt.call(method, args);
  } catch (e) {
    showError(humanize(e));
    throw e;
  }
}
function humanize(e) {
  return {
    'permission-denied': 'This needs a permission the extension was not granted.',
    'invalid-argument': 'Bad request: ' + e.message,
    'not-connected': 'No VPN session is up right now.',
    'internal': 'Something went wrong on the host side.',
  }[e.code] || String(e && e.message || e);
}
```

## 5. Фоновая задача, которая опрашивает API

Создайте проект с `--template background`, затем в `worker.js`:

```js
const res = await window.soraExt.call('net.fetch', {url: 'https://api.example.com/status'});
if (res.status !== 200) throw new Error('HTTP ' + res.status);
console.log('poll ok');
```

В манифесте нужны возможность `background` и разрешение `background`, разрешение `net.fetch`, `background_task: {"interval_minutes": 60, "entry": "worker.js"}` и `network_hosts: ["api.example.com"]`.

Указанный интервал это пожелание: он ограничивается промежутком от 15 минут до 7 дней. `network_hosts` сверяется строго: `api.example.com` подходит только к самому себе, `*.example.com` подходит к поддоменам, но не к самому домену.

Перед запуском задачи подключите VPN. Её соединения HTTPS и DNS идут через закрытый локальный вход с паролем, закреплённый за VPN или цепочкой. Обычные правила «Напрямую» и «Блокировать» на него не действуют. Так же это работает и в чистом TUN. При прямом подключении, обходе без сервера, группах со смешанными путями, готовых профилях Xray, а также без подключения или во время восстановления вызов отклоняется с `not-connected`. DNS обращается к `1.1.1.1:53` по TCP внутри VPN, системный DNS не используется.

## 6. Что проверить в панели

```sh
sora-ext serve --fixtures fixtures.json
```

`fixtures.json` задаёт данные имитации:

```json
{
  "connections": [{"id": "c1", "process": "chrome", "host": "example.com",
                   "up_bytes": 10, "down_bytes": 20}],
  "servers": [{"id": "s1", "name": "DE-01", "country": "DE", "latency_ms": 42}]
}
```

Затем:

1. Откройте панель. Отображаются ли в ней эти данные?
2. Уберите разрешение в копии манифеста. Справляется ли панель с `permission-denied`?
3. Отправьте каждое событие через `POST /__soraext__/event`. Обновляется ли состояние?
4. Откройте `GET /__soraext__/calls`. Ожидаемая ли там последовательность вызовов?
5. Передайте мусор в `setSettings`. Отклоняет ли его проверка?

## 7. Перед публикацией

```sh
sora-ext validate   # gate: must pass
sora-ext publish    # gate + policy: must pass
```

`publish` требует подписанный пакет без ошибок проверки и подтверждение опасных разрешений. Он выводит sha256 и запись для каталога. Перед отправкой перечитайте список разрешений: точно ли нужно каждое? Чем их меньше, тем охотнее расширению доверяют.

## 8. Темы и маршруты

Соберите и подпишите `examples/theme-midnight` или `examples/routing-split`, затем установите из файла. Приложение применит проверенные цвета темы и добавит правила включённых расширений к плану сессии. Таблицы стилей в темах не учитываются. Названия цветов, проверка контраста и порядок правил описаны в [формате расширений](extensions.md#8-темы-и-правила-маршрутизации).

Подписанные профили обхода используют установленный в системе инструмент и включаются только явным выбором. Произвольной обработки пакетов нет. Смотрите [требования к профилям](extensions.md#83-профили-обхода).
