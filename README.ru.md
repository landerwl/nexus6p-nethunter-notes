# Nexus 6P (angler) — LineageOS 17.1 + Kali NetHunter 2026.3: заметки

**Языки:** [English](README.md) | Русский

Экспериментальные заметки по Huawei/Google Nexus 6P (angler) на LineageOS 17.1
(Android 10) с Kali NetHunter 2026.3, Magisk 31.1 и портом Google Camera.
Это не готовый образ и не поддерживаемый продукт.

> **Статус: эксперимент, один телефон.** Сборка собрана и проверена 18.12.2026.
> В основном всё работает; известные ограничения — ниже. Перед прошивкой
> прочитай [docs/install.md](docs/install.md) и
> [docs/troubleshooting.md](docs/troubleshooting.md).

**Сделано не-разработчиком с помощью ИИ. Без гарантий.** См. [NOTICE.md](NOTICE.md).

## Что работает (проверено на референсном устройстве)

- LineageOS 17.1 (Android 10) — последняя доступная сообществу сборка для
  angler (официальная поддержка закончилась на 15.1; неофициальная 17.1 от
  19.08.2020).
- Kali NetHunter 2026.3 (Magisk-модуль 1.4.0) со штатным NetHunter-ядром
  (`3.10.108-yesimxev`) и chroot Kali Rolling 2026.3
  (`/data/local/nhsystem/kali-arm64`).
- Root Magisk 31.1 с Zygisk; выдача root в Magisk 31.x — заранее во вкладке
  «Superuser» (интерактивных запросов больше нет).
- HID-гаджет: `/dev/hidg0` (клавиатура) и `/dev/hidg1` (мышь) видны
  USB-хосту; ввод с клавиатуры проверен через `hid-keyboard`.
- Монитор-режим Nexmon на встроенном Broadcom BCM4358: сырые кадры 802.11
  снимаются `tcpdump` и разбираются `tshark` после исправления linktype pcap
  (см. [docs/nethunter-hid-monitor.md](docs/nethunter-hid-monitor.md)).
- Порты Google Camera: PXv1.1 (GCam 6.3.020), cstark27 MGC 5.1.018 и Urnyx05
  7.3 запускаются на Android 10; фото (4032x3024), видео (1920x1080 H.264) и
  фронталка (2448x3264) проверены на PX 6.3 и MGC 5.1. GApps нет — используется
  Gcam Services Provider.
- F-Droid, Aurora Store (анонимная сессия) и Huawei AppGallery (при первом
  запуске ставит Huawei ID/HMS) работают.
- ADB по Wi-Fi можно сделать постоянным: `persist.adb.tcp.port=5555`.

## Известные ограничения

- Android 10 с патчами августа 2020: не для банков и чувствительных аккаунтов.
  SELinux — Enforcing, `/data` зашифрован (FBE).
- Загрузка с NetHunter-ядром на этом железе занимает ~3–5 минут.
- Нет Night Sight: порты, которые запускаются на angler, дают только «Фото» и
  «Видео». BSG GCam 8.1 (с Night Sight) показал чёрный видоискатель.
- `airodump-ng` не разбирает кадры в этой конфигурации (libpcap отдаёт не-802.11
  linktype); используй `tcpdump` + `scripts/fixpcap.py` + `tshark`/`aircrack-ng`.
- Монитор-режим рвёт Wi-Fi; `monstop-nh` + `svc wifi enable` возвращают сеть,
  иногда помогает только перезагрузка.
- USB-C порт Nexus 6P — известное слабое место. На референсном устройстве
  данные периодически пропадали, хотя зарядка шла (VBUS есть, гаджет
  `DISCONNECTED`); помогало переподключение, переворот штекера USB-C или другой
  кабель/порт. Для fastboot/TWRP нужны рабочие данные.
- `airodump`/инъекция не проверялись; проверен только захват в монитор-режиме.
- Приложению NetHunter нужны busybox и выданный root; Magisk 31.1 ругается на
  «сторонний su», если не пропатчить busybox-апплеты NetHunter — см.
  [docs/troubleshooting.md](docs/troubleshooting.md).

## Содержимое репозитория

| Путь | Что внутри |
|---|---|
| [docs/install.md](docs/install.md) | Пошаговая сборка: TWRP, LineageOS 17.1, Magisk, NetHunter как Magisk-модуль, фиксы busybox/Magisk, GCam, F-Droid/Aurora/AppGallery |
| [docs/nethunter-hid-monitor.md](docs/nethunter-hid-monitor.md) | HID-тест, монитор-режим Nexmon, `kalilibnexmon.so`, правка linktype pcap, порядок захвата |
| [docs/troubleshooting.md](docs/troubleshooting.md) | Все грабли и как они решались |
| [scripts/post-fs-data.patched.sh](scripts/post-fs-data.patched.sh) | Патченый `post-fs-data.sh` модуля NetHunter (busybox реальным файлом, пропуск applet `su`) |
| [scripts/fixpcap.py](scripts/fixpcap.py) | Правка linktype pcap (Ethernet → IEEE 802.11) для съёмки Android `tcpdump` |
| [scripts/monitor-capture.sh](scripts/monitor-capture.sh) | Помощник на устройстве: включить монитор, снять tcpdump, вернуть Wi-Fi |
| [scripts/backup-partitions.sh](scripts/backup-partitions.sh) | Помощник: снять boot/recovery/persist/modem в `/sdcard` (конфиденциально — не публиковать) |
| [TESTED-ENVIRONMENT.md](TESTED-ENVIRONMENT.md) | Точные сборки, версии и что проверялось |

Бэкапы, APK, pcap, ключи и личные данные в репозиторий сознательно **не входят**.

## Ссылки

- LineageOS 17.1 для angler (XDA, неофициальная сборка, 19.08.2020):
  <https://xdaforums.com/t/rom-unofficial-lineageos-17-1-for-nexus-6p-angler.4012099/>
- TWRP для angler: <https://twrp.me/angler/>
- Kali NetHunter 2026.3 angler (Android 10, «los-ten»):
  <https://artifacts.kali.org/images-nethunter/nethunter-installer/kali-2026.3/>
- Magisk: <https://github.com/topjohnwu/Magisk/releases>
- Исходники ядра NetHunter / `kalilibnexmon.so` для angler:
  <https://gitlab.com/kalilinux/nethunter/build-scripts/kali-nethunter-kernels>
- GCam: cstark27 <https://www.celsoazevedo.com/files/android/google-camera/dev-cstark27/>,
  Urnyx05 <https://www.celsoazevedo.com/files/android/google-camera/dev-urnyx05/>
- Gcam Services Provider: <https://github.com/lukaspieper/Gcam-Services-Provider>
- F-Droid: <https://f-droid.org/F-Droid.apk>

## Проверенное окружение

См. [TESTED-ENVIRONMENT.md](TESTED-ENVIRONMENT.md). Кратко: Nexus 6P (angler),
LineageOS `17.1-20200819-UNOFFICIAL-angler`, ядро `3.10.108-yesimxev`,
Magisk 31.1, NetHunter 2026.3, Kali Rolling 2026.3.
