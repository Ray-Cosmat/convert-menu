# convert-menu

**Локальная конвертация файлов из контекстного меню файлового менеджера.** ПКМ по файлу → *Конвертировать* → выбираешь формат → рядом с оригиналом появляется файл с тем же именем и новым расширением. Без графического приложения, без загрузки файлов в интернет и без телеметрии: всё работает на твоём компьютере через проверенные программы (ffmpeg, ImageMagick, LibreOffice, pandoc, poppler).

[English version](file:///home/ray-cosmat/Downloads/convert-menu%20(extracted)/convert-menu/README.md)

Идея навеяна [VERT](https://github.com/VERT-sh/vert) (картинки, аудио, видео и документы), но здесь это небольшой скрипт, который встраивается в файловый менеджер, а не веб-страница. Проект никак не связан с VERT.

```
photo.png    ──►  photo.jpg
song.flac    ──►  song.opus
clip.mkv     ──►  clip.mp4
report.docx  ──►  report.pdf
```

## Возможности

- Один пункт в контекстном меню либо по пункту на каждый формат; предлагаются только форматы, которые подходят для выбранного файла.

- Результат сохраняется рядом с исходником под тем же именем. Существующие файлы не перезаписываются (`photo (1).jpg`, `photo (2).jpg`, …).

- Можно выделить сразу несколько файлов: предлагаются форматы, общие для всех.

- Работает со многими файловыми менеджерами (см. [таблицу](#поддержка-файловых-менеджеров)) и дистрибутивами.

- Недостающие программы определяются автоматически: форматы, которые нельзя получить, просто не показываются.

- Уведомление об успехе или ошибке; подробности пишутся в `~/.cache/convert-menu.log`.

- Интерфейс на русском и английском (по языку системы).

- Один Python-файл, никаких Python-зависимостей (только стандартная библиотека).

## Что умеет конвертировать

| Тип | Из | В |
| - | - | - |
| Картинки | png, jpg/jpeg, webp, gif, bmp, tiff, ico, avif\*, heic\*, svg\* | png, jpg, webp, avif\*, gif, bmp, tiff, ico, pdf |
| Анимированный GIF | gif | mp4, webm (и форматы картинок выше, первый кадр) |
| Аудио | mp3, wav, flac, ogg, opus, m4a, aac, wma, aiff | mp3, wav, flac, ogg, opus, m4a, aac |
| Видео | mp4, mkv, webm, avi, mov, flv, wmv, m4v, mpg | mp4, mkv, webm, avi, mov, gif, а также только звук: mp3, ogg, opus, flac, wav, m4a |
| Текстовые документы | doc, docx, odt, rtf | pdf, docx, odt, rtf, txt, html; docx/odt ещё в md, epub |
| Таблицы | xls, xlsx, ods, csv | pdf, xlsx, ods, csv, html |
| Презентации | ppt, pptx, odp | pdf, pptx, odp |
| Разметка и книги | md, html, txt, rst, tex, epub | md, html, docx, odt, epub, txt, rst |
| PDF | pdf | png, jpg (только первая страница), txt |


\* зависит от того, как собран твой ImageMagick (libheif / librsvg). Команда `convert-menu --doctor` покажет, что именно он умеет читать и записывать.

## Установка

Нужно: Linux, Python 3.9+ и программы-конвертеры для нужных тебе форматов (см. ниже).

```
git clone https://github.com/TheXtroin/convert-menu.git
cd convert-menu
./install.sh --deps        # поставит конвертеры через пакетный менеджер (сначала спросит)
```

Что делает `install.sh`: копирует `convert-menu` в `~/.local/bin`, затем добавляет пункты в каждый найденный поддерживаемый файловый менеджер. Полезные параметры:

| Параметр | Значение |
| - | - |
| `--deps` | поставить конвертеры через pacman / apt / dnf / zypper / xbps / apk (покажет команду и спросит) |
| `-y` | не спрашивать подтверждение при установке пакетов |
| `--integrate ski,thunar` | выбрать файловые менеджеры вручную (по умолчанию `auto`, `all` для всех) |
| `--no-integrate` | только скопировать скрипт |
| `--picker` | один пункт *Конвертировать…* с меню выбора формата (Ski, Thunar) |
| `--prefix DIR` | установить в другое место, например `/usr/local` |


Удаление: `./uninstall.sh` (убирает скрипт и все созданные им пункты; твои собственные пункты не трогает).

### Зависимости по дистрибутивам

Нужны только программы для тех форматов, которые тебе интересны; `install.sh --deps` использует эти же списки.

| Дистрибутив | Команда |
| - | - |
| Arch / Manjaro / EndeavourOS | `sudo pacman -S --needed ffmpeg imagemagick libheif librsvg libreoffice-fresh pandoc-cli poppler libnotify` |
| Debian / Ubuntu / Mint | `sudo apt install ffmpeg imagemagick libreoffice-writer libreoffice-calc libreoffice-impress pandoc poppler-utils libnotify-bin` |
| Fedora | `sudo dnf install ffmpeg-free ImageMagick libheif libreoffice-writer libreoffice-calc libreoffice-impress pandoc poppler-utils libnotify` (для mp3/h264 подключи RPM Fusion и поставь `ffmpeg`) |
| openSUSE | `sudo zypper install ffmpeg ImageMagick libreoffice-writer libreoffice-calc libreoffice-impress pandoc-cli poppler-tools libnotify-tools` |
| Void | `sudo xbps-install -S ffmpeg ImageMagick libreoffice pandoc poppler-utils libnotify` |
| Alpine | `sudo apk add ffmpeg imagemagick libreoffice pandoc poppler-utils libnotify` |


Ещё нужна одна программа для меню выбора формата: любая из `wofi`, `fuzzel`, `rofi`, `bemenu`, `dmenu`, `zenity`, `kdialog`, `yad` (или `fzf`, если запуск из терминала). Для пунктов «по одному на формат» (Ski, Thunar) она не нужна.

> Названия пакетов проверены лишь частично (Debian/Ubuntu: по системе Ubuntu 24.04); остальные составлены по обычным названиям в дистрибутивах и могут потребовать небольших правок. Если название неверное, создай issue или pull request.

## Поддержка файловых менеджеров

| Файловый менеджер | Как встраивается | Что получаешь |
| - | - | - |
| **Ski** | плагин *Custom actions*: JSON-файлы в `~/.config/ski/actions/` | по пункту на формат (или один *Конвертировать…* с `--picker`). Включи плагин: Settings → Plugins → Custom actions |
| **Thunar** | пользовательские действия в `~/.config/Thunar/uca.xml` | подменю *Конвертировать* с пунктом на каждый формат; перезапусти Thunar: `thunar -q` |
| **Nautilus** (GNOME Files) | скрипт в `~/.local/share/nautilus/scripts/` | *Скрипты → Конвертировать…* открывает меню формата |
| **Caja** (MATE) | скрипт в `~/.config/caja/scripts/` | *Скрипты → Конвертировать…* |
| **Nemo** (Cinnamon) | `~/.local/share/nemo/actions/convert-menu.nemo_action` | *Конвертировать…* |
| **Dolphin** (KDE) | service menu в `~/.local/share/kio/servicemenus/` | *Конвертировать…* |
| **PCManFM / PCManFM-Qt** (LXDE, LXQt) | `~/.local/share/file-manager/actions/` | *Конвертировать…* |
| **Терминальные менеджеры** (ranger, lf, yazi, nnn, mc, …) | привяжи клавишу сам | меню через `fzf` или нумерованный список |


Добавить пункты: `convert-menu --integrate auto` (или список, например `--integrate nemo,dolphin`), убрать: `convert-menu --remove all`.

Терминальные менеджеры, примеры (точный синтаксис смотри в документации своего менеджера):

```
# ranger (rc.conf)
map X shell convert-menu %s
# lf (lfrc)
map X $convert-menu $fx
```

> **Статус.** Движок конвертации и создаваемые пункты проверены автоматически (`tests/smoke.sh`) на Ubuntu 24.04 с ffmpeg, ImageMagick 6, LibreOffice, pandoc и poppler. Пункты написаны по документации каждого файлового менеджера, но то, как именно каждый из них их показывает (названия, подменю, перезапуск), проверено не везде. Если что-то выглядит не так, создай issue и приложи вывод `convert-menu --doctor`.

## Использование

Из файлового менеджера достаточно нажать ПКМ. Из терминала:

```
convert-menu photo.png                 # выбрать формат из меню
convert-menu --to jpg photo.png        # конвертировать сразу
convert-menu --to mp3 *.flac           # сразу несколько файлов
convert-menu --list video.mkv          # какие форматы доступны?
convert-menu --doctor                  # какие программы, меню и файловые менеджеры найдены?
```

### Меню выбора формата

Программа для меню выбирается автоматически (сначала та, что подходит твоему окружению). Чтобы использовать свою, задай команду в стиле dmenu:

```
export CONVERT_MENU_PICKER="rofi -dmenu -p Convert"   # читает варианты из stdin, печатает выбранный
```

При запуске из терминала меню это `fzf` (если установлен) или нумерованный список.

### Настройки

| Переменная | Значение |
| - | - |
| `CONVERT_MENU_PICKER` | команда в стиле dmenu для меню выбора формата |
| `CONVERT_MENU_LANG` | `en` или `ru` (по умолчанию из `LANG`) |


Параметры качества (JPEG 92, x264 CRF 23, MP3 VBR q2 и т. д.) это обычные константы в начале скрипта, их легко поменять.

## Если что-то не работает

- **Нужного формата нет в списке.** Запусти `convert-menu --doctor`. Формат показывается, только если установлена его программа и (для картинок) твой ImageMagick умеет его записывать.

- **Ничего не происходит / нет уведомлений.** Установи `libnotify` (`notify-send`). Ошибки всегда пишутся в `~/.cache/convert-menu.log`.

- **Меню не появляется.** Установи одну из программ для меню, перечисленных выше, или задай `CONVERT_MENU_PICKER`.

- **Пунктов нет в файловом менеджере.** Перезапусти его (`thunar -q`, `nautilus -q`, `nemo -q`); в Ski включи *Custom actions*; в старых версиях Plasma 5 service menus могут лежать в `~/.local/share/kservices5/ServiceMenus/` (скопируй туда `convert-menu.desktop`).

- **Картинка → PDF не работает на Debian/Ubuntu.** В `policy.xml` ImageMagick PDF может быть запрещён; при желании поправь `/etc/ImageMagick-6/policy.xml` (или `-7`).

- **Конвертация через LibreOffice в первый раз медленная.** Он создаёт свой профиль в `/tmp` (поэтому работает и при открытом LibreOffice).

## Ограничения

- PDF → картинка конвертирует только первую страницу; PDF → docx не поддерживается.

- Вёрстка офисных документов после конвертации может немного отличаться (их рендерит LibreOffice).

- Видео перекодируется и может конвертироваться долго; конвертация «с потерями в с потерями» ухудшает качество.

- Нет архивов, OCR и диалога с настройками. Pull request'ы приветствуются.

## Как это работает

`convert-menu` смотрит на расширения выбранных файлов, строит список целевых форматов по установленным программам, спрашивает тебя (или берёт `--to`) и запускает нужный конвертер, записывая результат во временный скрытый файл в той же папке. При успехе файл переименовывается в итоговый, при ошибке удаляется, поэтому недописанных результатов не остаётся.

| Конвертер | Для чего |
| - | - |
| ImageMagick | картинки |
| ffmpeg | аудио, видео, анимированный GIF |
| LibreOffice (headless) | doc/docx/odt/rtf, xls/xlsx/ods/csv, ppt/pptx/odp |
| pandoc | md, html, txt, rst, tex, epub, docx/odt → md |
| poppler | PDF → png/jpg/txt |


## Разработка

```
sh tests/smoke.sh        # конвертирует сгенерированные файлы; тесты без нужных программ пропускаются
```

Чтобы добавить формат: впиши его в таблицы в начале `convert-menu` (списки источников и целей) и, если нужны особые параметры, в `AUDIO_ARGS` / `VIDEO_ARGS` или в подходящую функцию `conv_*`.

## Лицензия

MIT, см. [LICENSE](file:///home/ray-cosmat/Downloads/convert-menu%20(extracted)/convert-menu/LICENSE).

