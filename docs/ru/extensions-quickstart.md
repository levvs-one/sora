# Первое расширение за 10 минут

Соберём панель со статистикой соединений. Нужен Go, чтобы собрать `sora-ext`. Flutter и исходники приложения не нужны.

Точные требования описаны в [формате расширений](extensions.md), методы в [справочнике API](extensions-api.md), готовые рецепты в [примерах](extensions-cookbook.md).

## 0:00, соберите `sora-ext`

```sh
cd tools/sora-ext
go build -o sora-ext ./cmd/sora-ext
# put it on PATH, e.g. sudo install sora-ext /usr/local/bin
```

## 0:01, создайте проект

```sh
sora-ext scaffold com.example.stats --author "Jane Doe" --identity github:janedoe
cd stats
```

Появятся `sora-extension.json` (манифест), `panel.html`, `sora-ext.d.ts` (определения TypeScript для `window.soraExt`), README и новая пара ключей для подписи: `.sora/author.key` секретный, его храните у себя и никогда не коммитьте, `author.pub` открытый.

## 0:02, режим разработки

```sh
sora-ext dev
```

Проект открывается на `http://127.0.0.1:8377`, только на этом компьютере. Страница обновляется сама, а манифест проверяется при каждом сохранении. Подключение приложения к такому серверу пока только [описано](extensions-devmode.md). Для просмотра в браузере сейчас используйте `serve`, а для настоящего приложения соберите, подпишите и установите пакет, как описано ниже.

Нет приложения под рукой? Проверьте в обычном браузере:

```sh
sora-ext serve   # injects a mocked window.soraExt
```

Откройте `http://127.0.0.1:8378/panel.html`. Имитация проверяет разрешения так же, как настоящее приложение, и записывает каждый вызов API в `/__soraext__/calls`. События отправляются так:

```sh
curl -X POST http://127.0.0.1:8378/__soraext__/event -d '{"kind":"session.connected"}'
```

## 0:05, сделайте по-своему

`panel.html` уже показывает соединения и отправляет пробное уведомление. Весь API это `window.soraExt` (смотрите `sora-ext.d.ts`):

```js
const conns = await window.soraExt.call('getConnections');
await window.soraExt.call('notify', {title: 'Hi', body: '...'});
const settings = await window.soraExt.call('getSettings');
await window.soraExt.call('setSettings', {refresh_seconds: 10});
window.soraExt.onEvent((kind) => { /* session.connected … */ });
```

Вызов метода без разрешения отклоняет промис. Просите в `permissions` файла `sora-extension.json` только то, что действительно нужно.

## 0:07, проверьте

```sh
sora-ext validate
```

Ошибка указывает на `файл:строка:столбец` и подсказывает исправление, например:

```
error[unknown-permission]: unknown permission "net.fech"
  --> sora-extension.json:17:5
 17 |     "net.fech"
   |     ^^^^^^^^^^ did you mean "net.fetch"?
```

`validate` проверяет проект перед публикацией, `publish` запускает его тоже.

## 0:08, соберите, подпишите, опубликуйте

```sh
sora-ext pack . -o /tmp/stats.soraext
sora-ext sign --key .sora/author.key /tmp/stats.soraext
sora-ext publish /tmp/stats.soraext
```

`publish` убеждается, что проверка пройдена, пакет подписан, а опасные разрешения подтверждены (`--ack-dangerous`). Затем выводит хеш файла и готовую запись для каталога.

## 0:10, установите

В приложении откройте «Расширения», «Установить из файла» и выберите `/tmp/stats.soraext`. Приложение проверяет архив и подпись, хранит разрешения и само ведёт установку, обновление, откат, включение, настройки, кэш каталога и отзывы. Просмотрите разрешения и включите расширение. Если новая версия попросит больше, приложение спросит ещё раз.

## Что дальше

- [Справочник API](extensions-api.md): все методы, события и коды ошибок
- [Примеры](extensions-cookbook.md): формы настроек, темы, фоновые задачи, проверка
- [Режим разработки](extensions-devmode.md): что требуется от приложения
- `examples/hello-panel`: самая маленькая рабочая панель, которую можно собрать, подписать и установить

Фоновые задачи, темы и правила маршрутизации в приложении тоже работают. Начните с `sora-ext scaffold --template background`, `examples/theme-midnight` или `examples/routing-split`. Фоновые задачи используют `window.soraExt.call` и `console.log` и запускаются по расписанию ядра, пока приложение открыто. Таблицы стилей в темах не учитываются. Подписанные профили обхода нужно выбрать явно, и для них требуется подходящий инструмент в системе; произвольной обработки пакетов нет. Точные требования описаны в [формате расширений](extensions.md).
