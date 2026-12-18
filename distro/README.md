# MopsOS NVIDIA Edition

Исходники первой версии Live-системы на Debian 13 (Trixie), amd64. Рабочий стол — XFCE, установщик — Calamares с оформлением MopsOS. В образ включён пакет `nvidia-driver` из Debian и модуль ядра, собранный DKMS.

## Как это выглядит

1. Загрузиться с ISO или записанной флешки.
2. Выбрать **Install MopsOS with Nvidia Graphics**.
3. Откроется рабочий стол Live и появится запрос авторизации для запуска Calamares.
4. В установщике выбрать язык, диск и учётную запись. Запись на диск начинается после подтверждения в Calamares.

## Сборка

Нужен Linux-хост или виртуальная машина с Debian 13 amd64, доступом к интернету и правами root. Рекомендуется выделить около 40 ГБ свободного места и 8 ГБ RAM. Виртуальная машина под Windows подходит для сборки. Файл `debian-13.8.0-amd64-netinst.iso` в корне проекта можно использовать для установки Debian в VM. Он не является готовым образом MopsOS.

На Debian:

~~~sh
sudo apt update
sudo apt install live-build debootstrap
# Скопируйте папку distro на Linux-раздел, например в ~/mopsos-distro.
cd ~/mopsos-distro
sudo sh build.sh
~~~

По умолчанию сборка идёт в `/var/tmp/mopsos-build`. Итоговый ISO появится там. Для повторной сборки укажите новый каталог:

~~~sh
sudo env MOPS_BUILD_DIR=/var/tmp/mopsos-build-2 sh build.sh
~~~

Сборка скачивает пакеты из репозиториев Debian. Версии следуют текущему состоянию Trixie, поэтому побайтовая воспроизводимость пока не обеспечена. При переносе из Windows используйте файлы с окончаниями строк LF. Сборочный скрипт выставляет права исполнения для хуков и запускаемых файлов.

## Проверка

Сначала загрузите ISO в виртуальной машине с пустым виртуальным диском. Проверьте меню, запуск Live, Calamares и установку на этот диск. В обычной VM без проброса GPU драйвер NVIDIA не будет обслуживать виртуальную видеокарту.

На компьютере с поддерживаемой NVIDIA в Live выполните `nvidia-smi`. Проверьте также запуск после установки. При включённом Secure Boot модуль DKMS может потребовать регистрации ключа MOK. Поддержка конкретной видеокарты зависит от версии драйвера Debian. Для старых карт и некоторых новейших моделей может потребоваться другой драйвер.

## Где менять

- `config/package-lists/mopsos.list.chroot` — пакеты.
- `config/includes.chroot/usr/share/mopsos/` — исходный логотип, готовые PNG обоев, меню и загрузки, оформление Calamares.
- `config/includes.chroot/usr/share/plymouth/themes/mopsos/` — тема экрана загрузки.
- `tools/generate-artwork.ps1` — повторное создание PNG из исходного логотипа на Windows.
- `config/hooks/live/0500-mopsos.hook.chroot` — настройка системы и проверка наличия модуля NVIDIA.
- `config/hooks/live/0900-menu.hook.binary` — название пункта загрузки.
- `config/includes.chroot/etc/xdg/autostart/` — запуск установщика и настройка фона.

## Ограничения

Это исходники предварительной версии. Сборка ISO и установка на реальном оборудовании ещё требуют проверки. NVIDIA-драйвер предустановлен для всех запусков данного образа. Работу графики без NVIDIA, в том числе на гибридных ноутбуках, следует проверить отдельно. Для публичного распространения проверьте условия распространения компонентов NVIDIA и подготовьте процесс обновлений.

Документация — [Debian Live Manual](https://live-team.pages.debian.net/live-manual/html/live-manual.en.html), [Debian NVIDIA](https://wiki.debian.org/NvidiaGraphicsDrivers), [Calamares settings for Debian](https://salsa.debian.org/live-team/calamares-settings-debian).
