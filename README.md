# improved-distro

## НАВАЙБКОЖЕНО!!

Моя персональная сборка [Bazzite](https://bazzite.gg/) для основного компьютера. Она сохраняет привычный игровой и десктопный набор Bazzite, но сразу содержит нужные мне программы, драйверы и несколько аппаратных исправлений.

Готовый образ публикуется здесь:

```text
ghcr.io/mrvokintos/improved-distro:latest
```

Сборка рассчитана на KDE и видеокарту NVIDIA, поддерживаемую открытыми модулями ядра NVIDIA в Bazzite.

## Что изменено

В образ уже входят:

- Helium (`helium-bin` из COPR `imput/helium`) и минималистичный Brave Origin;
- Firefox с языковыми пакетами;
- Visual Studio Code;
- Discord Phoenix (Linux development-сборка);
- Telegram Desktop;
- PortProtonQt;
- Throne;
- Docker (Docker CE, CLI, Buildx, Compose) со службой docker.socket;
- ckb-next для настройки поддерживаемых устройств Corsair;
- офисные шрифты для документов в OnlyOffice Flatpak: оригинальный Times New Roman, Liberation, Carlito, Caladea и Montserrat;
- драйвер и служебная программа для принтера Epson;
- SANE и KDE Skanpage для сетевого сканирования на Epson L355.

Сканер подключается напрямую через `epson2`. Остальные SANE-драйверы и дополнительное WSD-обнаружение отключены, чтобы поиск устройства не создавал дубликат и не задерживал запуск программы.

Оригинальный Times New Roman скачивается как четыре готовых `.ttf` из [репозитория шрифтов](https://github.com/misuchiru03/font-times-new-roman). Сборка закреплена на конкретном коммите и сверяет SHA-256 каждого файла с шрифтами из [Microsoft Core Fonts](https://sourceforge.net/projects/corefonts/files/the%20fonts/final/). Шрифты сразу устанавливаются в `/usr/share/fonts` и доступны OnlyOffice Flatpak. После обновления системы перезапустите редактор, если он был открыт.

Во время каждой сборки загружается последний стабильный релиз Throne. Для установки используется официальный Fedora RPM, а его контрольная сумма сверяется с digest, опубликованным GitHub.

При каждой сборке через `just build` используется текущий коммит ветки `main` [DiscordPhoenixPatcher](https://github.com/Vendicated/DiscordPhoenixPatcher). Коммит записывается в журнал сборки. Патчер скачивает актуальную Linux-сборку Phoenix с серверов Discord, сверяет её SHA-256 по манифесту Discord и применяет патч.

Также в образе:

- удалён Waydroid вместе с интеграцией Bazzite;
- Firefox установлен как обычный RPM с включённым аппаратным декодированием NVDEC на NVIDIA;
- Flatpak-версии Firefox, Brave Browser, VS Code и Discord заблокированы;
- настроены права Docker: пользователи из группы `wheel` автоматически добавляются в группу `docker`;
- отключены навязчивые уведомления об обновлении в Visual Studio Code;
- добавлено исправление прокрутки для Logitech G502 X LS;
- `/opt` сделан частью неизменяемого образа, чтобы приложения из RPM не теряли свои файлы после обновления системы.

## Установка

Перед переключением дождитесь успешного завершения последней сборки в GitHub Actions и сохраните важные данные.

```bash
sudo bootc switch ghcr.io/mrvokintos/improved-distro:latest
sudo systemctl reboot
```

После перезагрузки состояние системы можно проверить командой:

```bash
sudo bootc status
```

Домашняя папка и остальные данные в `/var` сохраняются. Локальные настройки из `/etc` объединяются с настройками нового образа. Вручную изменённые файлы в `/usr` при обновлении заменяются содержимым образа.

## Обновления и откат

Образ регулярно пересобирается на свежей стабильной базе Bazzite. Обновления базового образа отслеживает Renovate. GitHub Actions собирает и проверяет образ, переупаковывает его слои, подписывает и публикует результат. Для переупаковки сначала запускается Chunkah. Если он завершится с ошибкой, сборка повторяет этот шаг через rpm-ostree.

Проверить наличие обновления вручную:

```bash
sudo bootc update
```

Вернуться к предыдущему развёртыванию:

```bash
sudo bootc rollback
sudo systemctl reboot
```

Вернуться на обычный Bazzite:

```bash
sudo bootc switch ghcr.io/ublue-os/bazzite-nvidia-open:stable
sudo systemctl reboot
```

Если система не загружается, предыдущее развёртывание можно выбрать в меню загрузчика.

## Проверка подписи

Опубликованные образы подписываются Cosign. Публичный ключ находится в [`cosign.pub`](./cosign.pub).

```bash
cosign verify \
  --key cosign.pub \
  ghcr.io/mrvokintos/improved-distro:latest
```

## Локальная сборка

Для локальной сборки нужны Podman и `just`:

```bash
just build improved-distro latest
```

Основные файлы проекта:

- [`Containerfile`](./Containerfile) — базовый образ и запуск сборки;
- [`build_files/build.sh`](./build_files/build.sh) — установка и удаление пакетов;
- [`build_files/rpms`](./build_files/rpms) — локальные RPM для принтера Epson;
- [`system_files`](./system_files) — файлы, добавляемые непосредственно в систему;
- [`.github/workflows/build.yml`](./.github/workflows/build.yml) — сборка, подпись и публикация образа.

## Важно

Это личная сборка, а не официальный продукт Bazzite, Universal Blue или Fedora. Используйте её только если понимаете, чем кастомный системный образ отличается от обычной установки Linux.
