<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/mark-dark.svg">
  <img src="docs/images/mark-light.svg" width="72" alt="">
</picture>

# Sora

VPN-клиент для Windows, Mac, Linux, Android и роутеров.<br>Вставьте ссылку подписки и нажмите на знак.

[**Скачать**](https://sora.it.com/download/) &nbsp;&nbsp; [Документация](https://sora.it.com/docs/) &nbsp;&nbsp; [Что нового](CHANGELOG.md) &nbsp;&nbsp; [Поддержать](https://sora.it.com/support/) &nbsp;&nbsp; [English](README.en.md)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/images/sora-dark-ru.png">
  <img src="docs/images/sora-light-ru.png" alt="Sora на компьютере и на телефоне">
</picture>

</div>

## Установка

**Windows 10 и 11, 64 бита.** Скачайте [установщик](https://github.com/levvs-one/sora/releases/latest) или выполните в PowerShell:

```powershell
irm https://github.com/levvs-one/sora/releases/latest/download/install.ps1 | iex
```

**Linux.** Debian, Ubuntu, Fedora, openSUSE и Arch, x64 и ARM64:

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh
```

**Mac с macOS 13 и новее,** процессоры Apple и Intel. Выполните в Терминале:

```sh
curl -fsSL https://github.com/levvs-one/sora/releases/latest/download/install.sh | sh
```

**Android 8 и новее.** Скачайте файл `arm64.apk` со [страницы релизов](https://github.com/levvs-one/sora/releases/latest) и откройте его на телефоне.

**Роутер с OpenWrt, Keenetic, ASUS или MikroTik.** Sora для всей домашней сети ставится [отдельно](docs/routers.md).

**Windows 7, 8, 8.1, Android 7 и 32-битные телефоны.** Для них есть отдельное приложение [Sora Legacy](https://legacy.sora.it.com/).

Установщик Windows пока без сертификата, поэтому SmartScreen может предупредить о неизвестном издателе. Подписи Apple у приложения для Mac тоже пока нет. Как проверить подпись файлов, написано в [установке](docs/install.md).

## Что умеет

- **Серверы.** Подписки, отдельные ссылки, QR-коды и JSON Xray. Остаток трафика и срок видны сразу.
- **Протоколы.** VLESS, VMess, Trojan, Shadowsocks, Hysteria2, TUIC, WireGuard и AmneziaWG, с REALITY и XHTTP.
- **Режимы.** VPN, прокси, оба сразу или Zapret без сервера. Zapret работает и вместе с VPN.
- **Kill switch.** Если VPN оборвался, интернет не идёт мимо него. Строгий режим на Windows, Mac и Linux держит защиту даже после выхода из Sora и перезагрузки.
- **Маршруты.** Сайты, адреса и программы: через VPN, напрямую или под запретом.
- **Игры.** Свой сервер, DNS и путь для каждой игры, без лишних уведомлений. Включается само вместе с игрой.
- **Горячие клавиши.** На любое действие и любой сервер, работают поверх всех окон.
- **Проверки.** Скорость, утечки DNS и IPv6, соединения по программам.
- **Устройства.** Подписки и настройки переходят между вашими компьютерами по локальной сети, без аккаунта.
- **Расширения.** Каталог подписанных расширений, каждое просит только свои разрешения.

32 языка, светлая и тёмная темы.

## Приватность

Телеметрии нет. Sora сама обращается только к GitHub, за обновлениями и каталогом расширений. Каждый релиз подписан, и приложение проверяет подпись до установки. Подробнее в [безопасности](docs/security.md).

## Документация

[Начало работы](docs/getting-started.md), [если что-то не работает](docs/troubleshooting.md), [частые вопросы](docs/faq.md), [провайдерам](docs/providers.md), [авторам расширений](docs/ru/extensions-quickstart.md). Всё остальное в [docs](docs/README.md).

Нашли ошибку или не хватает функции, напишите в [issues](https://github.com/levvs-one/sora/issues). Об уязвимостях пишите по [SECURITY.md](SECURITY.md).

## Лицензия

Здесь лежат релизы, документация и каталог расширений. [Условия использования](LICENSE), [сторонние компоненты](THIRD-PARTY-NOTICES.md), [сборка и правки ядер](engine-build). Версии до 1.1.9 включительно распространяются по [GPL-3.0](LICENSE-GPL-3.0), исходники в [релизе 1.1.9](https://github.com/levvs-one/sora/releases/tag/v1.1.9).
