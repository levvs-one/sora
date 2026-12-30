# Sora на роутере

Sora на роутере ведёт через VPN всю домашнюю сеть: телевизор, приставку, телефоны гостей. На сами устройства ничего ставить не нужно.

| Роутер | Что поставить |
| --- | --- |
| OpenWrt 22.03 и новее | [пакет](#openwrt), настройка в LuCI |
| Keenetic, Netcraze | [пакет для Entware](#keenetic-и-netcraze) |
| ASUS с Asuswrt-Merlin | [пакет для Entware](#asus-с-asuswrt-merlin) |
| MikroTik с RouterOS 7 | [контейнер](#mikrotik) |

Нужен процессор x86-64, ARM64, ARMv7 или MIPS, 256 МБ оперативной памяти и 100 МБ свободного места. Если своей памяти у роутера мало, подойдёт флешка. На MikroTik с MIPS контейнеры не работают.

Всё, кроме MIPS и ARM, проверено в виртуальных машинах: OpenWrt 22.03, 23.05, 24.10 и 25.12, RouterOS 7.25.3, а для Keenetic и ASUS их правила сети и Entware. На настоящих роутерах Sora ещё не проверялась.

## OpenWrt

Обычному роутеру с 16 МБ памяти понадобится флешка с [extroot](https://openwrt.org/docs/guide-user/additional-software/extroot_configuration). Подключитесь к роутеру по SSH и выполните:

```sh
wget -O /tmp/sora.sh https://github.com/levvs-one/sora/releases/latest/download/sora-router.sh && sh /tmp/sora.sh
```

Скрипт сам определит процессор, скачает пакет, сверит его хеш и поставит вместе с зависимостями. Откройте страницу роутера, раздел «Services», «Sora».

## Keenetic и Netcraze

1. Поставьте на флешку Entware. Инструкция для вашей модели есть в базе знаний [Keenetic](https://support.keenetic.com/?lang=ru) и [Netcraze](https://support.netcraze.ru/?lang=ru), ищите «Установка репозитория Entware на USB-накопитель».
2. На странице роутера «Обновления и компоненты» добавьте «Протокол IPv6», «Поддержка открытых пакетов» и «Модули ядра подсистемы Netfilter».
3. Подключитесь к Entware по SSH и выполните:

```sh
opkg update && opkg install curl ca-bundle && curl -fLo /opt/tmp/sora.sh https://github.com/levvs-one/sora/releases/latest/download/sora-router.sh && sh /opt/tmp/sora.sh
```

Скрипт напишет адрес страницы Sora, обычно это `http://192.168.1.1:5340`. При первом входе придумайте для неё пароль.

## ASUS с Asuswrt-Merlin

1. На странице роутера, «Administration», «System», включите «Enable JFFS custom scripts and configs» и SSH.
2. Подключитесь по SSH, запустите `amtm` и поставьте Entware на флешку.
3. Выполните ту же команду, что для Keenetic, и откройте адрес, который напишет скрипт.

## MikroTik

Нужны RouterOS 7.25 или новее, процессор ARM64, ARMv7 или x86-64 и внешний диск, если своей памяти мало.

Поставьте пакет `container` с [сайта MikroTik](https://mikrotik.com/download) и разрешите контейнеры. RouterOS попросит подтвердить это кнопкой на корпусе или отключением питания:

```
/system/device-mode/update container=yes
```

Скачайте со [страницы релизов](https://github.com/levvs-one/sora/releases/latest) файл `sora-mikrotik` для своего процессора, положите его на роутер под именем `sora.tar` и выполните:

```
/interface/veth/add name=sora address=172.31.53.2/24 gateway=172.31.53.1
/ip/address/add address=172.31.53.1/24 interface=sora
/container/mounts/add list=sora src=/sora/data dst=/data
/container/add file=sora.tar interface=sora root-dir=/sora/root mountlists=sora dns=9.9.9.9 start-on-boot=yes logging=yes name=sora
/container/start [find name=sora]
```

Затем направьте через Sora домашнюю сеть. Здесь `bridge` это её интерфейс, а `ether1` провайдер:

```
/routing/table/add name=sora fib
/ip/route/add gateway=172.31.53.2 routing-table=sora check-gateway=ping
/routing/rule/add action=lookup table=main min-prefix=0
/routing/rule/add interface=bridge action=lookup table=sora
/ip/dhcp-client/set [find interface=ether1] use-peer-dns=no
/ip/dns/set servers=1.1.1.1 allow-remote-requests=yes
/ip/route/add dst-address=1.1.1.1/32 gateway=172.31.53.2 check-gateway=ping
```

Страница Sora открывается по адресу `http://172.31.53.2:5340`. Если контейнер остановить, интернет пойдёт мимо него. Какие устройства идут через VPN, выбирается в `/routing/rule`: вместо `interface=bridge` укажите `src-address`.

## Настройка

Вставьте ссылку на подписку или сервер и нажмите «Подключить». Дальше всё на одной странице:

| Строка | Что делает |
| --- | --- |
| Сервер | «Самый быстрый» или один выбранный, рядом отклик каждого |
| Через VPN | весь интернет, всё, кроме сайтов страны, или только выбранное: заблокированное в России, сервисы из списка и свои сайты |
| Устройства | какие устройства идут через VPN и что делать с новыми |
| Блокировать рекламу | домены рекламы не открываются ни на одном устройстве |
| Без VPN нет интернета | пока нет связи с сервером, интернета в сети нет |
| Ещё | IPv6, сети роутера, например гостевая, журнал и пароль страницы |

Страница роутера и устройства дома остаются доступны всегда, в том числе при включённом «Без VPN нет интернета».

В режиме «Только выбранное» устройства должны спрашивать адреса сайтов у роутера. Браузер, в котором включён свой защищённый DNS, спрашивает мимо роутера, и выбранные сайты откроются в нём мимо VPN. Выключите в нём «Безопасный DNS» или включите «DNS только через роутер» в разделе «Ещё»: тогда роутер не даст найти чужие DNS-серверы. Если в браузере защищённый DNS выбран вручную, без него сайты в этом браузере открываться не будут.

## Обновление

Выполните команду установки ещё раз, настройки сохранятся. На MikroTik остановите и удалите контейнер, положите новый `sora.tar` и повторите `/container/add` и `/container/start`: настройки лежат отдельно, в `/sora/data`.

## Если что-то не работает

OpenWrt:

```sh
sora-router status   # состояние и причина последней ошибки
sora-router log      # журнал
```

Keenetic и ASUS:

```sh
/opt/etc/init.d/S99sora status
/opt/etc/init.d/S99sora log
/opt/etc/init.d/S99sora forget-password   # забыли пароль страницы
```

Серверы olcRTC не участвуют в выборе «Самый быстрый». Выберите такой сервер вручную, и роутер один раз скачает для него отдельную программу.

## Удаление

```sh
apk del sora       # OpenWrt 25.12
opkg remove sora   # OpenWrt до 24.10, Keenetic и ASUS
```

Вместе с Sora уходят её правила файрвола и маршруты. Настройки OpenWrt остаются в `/etc/config/sora`.
