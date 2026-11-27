# convert-menu

**Convert files locally from your file manager's right-click menu.** Right-click a file → *Convert* → pick a format → the converted file appears next to the original, with the same name and the new extension. No GUI app, no upload, no telemetry: everything runs on your machine using the converters you already trust (ffmpeg, ImageMagick, LibreOffice, pandoc, poppler).

[Русская версия](file:///home/ray-cosmat/Downloads/convert-menu%20(extracted)/convert-menu/README.ru.md)

Inspired by [VERT](https://github.com/VERT-sh/vert) (same idea: images, audio, video and documents), but as a small script that plugs into your file manager instead of a web page. Not affiliated with VERT.

```
photo.png    ──►  photo.jpg
song.flac    ──►  song.opus
clip.mkv     ──►  clip.mp4
report.docx  ──►  report.pdf
```

## Features

- One entry in the right-click menu, or one entry per format; only formats that make sense for the selected file are offered.

- Result is saved next to the source with the same name. Existing files are never overwritten (`photo (1).jpg`, `photo (2).jpg`, …).

- Select several files at once; the formats common to all of them are offered.

- Works with many file managers (see [table](#file-manager-support)) and many distributions.

- Missing tools are detected automatically: formats you cannot convert are simply not shown.

- Desktop notifications when a conversion finishes or fails; details go to `~/.cache/convert-menu.log`.

- English and Russian interface (taken from your locale).

- Single Python file, no Python dependencies (standard library only).

## Supported conversions

| Type | From | To |
| - | - | - |
| Images | png, jpg/jpeg, webp, gif, bmp, tiff, ico, avif\*, heic\*, svg\* | png, jpg, webp, avif\*, gif, bmp, tiff, ico, pdf |
| Animated GIF | gif | mp4, webm (and the image formats above, first frame) |
| Audio | mp3, wav, flac, ogg, opus, m4a, aac, wma, aiff | mp3, wav, flac, ogg, opus, m4a, aac |
| Video | mp4, mkv, webm, avi, mov, flv, wmv, m4v, mpg | mp4, mkv, webm, avi, mov, gif, and audio only: mp3, ogg, opus, flac, wav, m4a |
| Text documents | doc, docx, odt, rtf | pdf, docx, odt, rtf, txt, html; docx/odt also to md, epub |
| Spreadsheets | xls, xlsx, ods, csv | pdf, xlsx, ods, csv, html |
| Presentations | ppt, pptx, odp | pdf, pptx, odp |
| Markup / e-books | md, html, txt, rst, tex, epub | md, html, docx, odt, epub, txt, rst |
| PDF | pdf | png, jpg (first page only), txt |


\* depends on how your ImageMagick was built (libheif / librsvg). `convert-menu --doctor` shows what yours can read and write.

## Install

Requirements: Linux, Python 3.9+, and the converters for the formats you want (see below).

```
git clone https://github.com/TheXtroin/convert-menu.git
cd convert-menu
./install.sh --deps        # installs the converters with your package manager, asks first
```

What `install.sh` does: copies `convert-menu` to `~/.local/bin`, then adds right-click entries to every supported file manager it finds. Useful options:

| Option | Meaning |
| - | - |
| `--deps` | install converters via pacman / apt / dnf / zypper / xbps / apk (shows the command and asks) |
| `-y` | do not ask before installing packages |
| `--integrate ski,thunar` | choose file managers explicitly (`auto` is the default, `all` for everything) |
| `--no-integrate` | only copy the script |
| `--picker` | a single *Convert…* entry that opens a format menu (Ski, Thunar) |
| `--prefix DIR` | install somewhere else, e.g. `/usr/local` |


Uninstall: `./uninstall.sh` (removes the script and every entry it created; your own entries are never touched).

### Dependencies by distribution

You only need the tools for the formats you care about; `install.sh --deps` uses these lists.

| Distribution | Command |
| - | - |
| Arch / Manjaro / EndeavourOS | `sudo pacman -S --needed ffmpeg imagemagick libheif librsvg libreoffice-fresh pandoc-cli poppler libnotify` |
| Debian / Ubuntu / Mint | `sudo apt install ffmpeg imagemagick libreoffice-writer libreoffice-calc libreoffice-impress pandoc poppler-utils libnotify-bin` |
| Fedora | `sudo dnf install ffmpeg-free ImageMagick libheif libreoffice-writer libreoffice-calc libreoffice-impress pandoc poppler-utils libnotify` (for mp3/h264 enable RPM Fusion and install `ffmpeg`) |
| openSUSE | `sudo zypper install ffmpeg ImageMagick libreoffice-writer libreoffice-calc libreoffice-impress pandoc-cli poppler-tools libnotify-tools` |
| Void | `sudo xbps-install -S ffmpeg ImageMagick libreoffice pandoc poppler-utils libnotify` |
| Alpine | `sudo apk add ffmpeg imagemagick libreoffice pandoc poppler-utils libnotify` |


You also need one program for the format menu: any of `wofi`, `fuzzel`, `rofi`, `bemenu`, `dmenu`, `zenity`, `kdialog`, `yad` (or `fzf` when started from a terminal). Per-format entries (Ski, Thunar) do not need it.

> Package names were only partly verified (the Debian/Ubuntu ones against an Ubuntu 24.04 system); the others come from the distributions' usual naming and may need small corrections. If a name is wrong, please open an issue or a pull request.

## File manager support

| File manager | How it is integrated | What you get |
| - | - | - |
| **Ski** | *Custom actions* plugin: JSON files in `~/.config/ski/actions/` | one entry per format (or one *Convert…* with `--picker`). Enable the plugin: Settings → Plugins → Custom actions |
| **Thunar** | custom actions in `~/.config/Thunar/uca.xml` | submenu *Convert* with one entry per format; restart Thunar with `thunar -q` |
| **Nautilus** (GNOME Files) | script in `~/.local/share/nautilus/scripts/` | *Scripts → Convert…* opens the format menu |
| **Caja** (MATE) | script in `~/.config/caja/scripts/` | *Scripts → Convert…* |
| **Nemo** (Cinnamon) | `~/.local/share/nemo/actions/convert-menu.nemo_action` | *Convert…* |
| **Dolphin** (KDE) | service menu in `~/.local/share/kio/servicemenus/` | *Convert…* |
| **PCManFM / PCManFM-Qt** (LXDE, LXQt) | `~/.local/share/file-manager/actions/` | *Convert…* |
| **Terminal file managers** (ranger, lf, yazi, nnn, mc, …) | bind a key yourself | menu via `fzf` or a numbered list |


Add entries with `convert-menu --integrate auto` (or a list such as `--integrate nemo,dolphin`), remove them with `convert-menu --remove all`.

Terminal file managers, examples (check your file manager's documentation for the exact syntax):

```
# ranger (rc.conf)
map X shell convert-menu %s
# lf (lfrc)
map X $convert-menu $fx
```

> **Status.** The conversion engine and the generated entries were tested automatically (`tests/smoke.sh`) on Ubuntu 24.04 with ffmpeg, ImageMagick 6, LibreOffice, pandoc and poppler. The entries follow each file manager's documented format, but how each file manager displays them has not been verified in every case (menu naming, sub-menus, restarting). If something looks wrong, open an issue and paste the output of `convert-menu --doctor`.

## Usage

From the file manager, just right-click. From a terminal:

```
convert-menu photo.png                 # pick a format from a menu
convert-menu --to jpg photo.png        # convert directly
convert-menu --to mp3 *.flac           # several files at once
convert-menu --list video.mkv          # which formats are available?
convert-menu --doctor                  # which tools / menus / file managers were found?
```

### The format menu

The menu program is chosen automatically (the one that matches your desktop first). To use your own, set a dmenu-style command:

```
export CONVERT_MENU_PICKER="rofi -dmenu -p Convert"   # reads choices from stdin, prints the choice
```

When started from a terminal the menu is `fzf` if installed, otherwise a numbered list.

### Settings

| Variable | Meaning |
| - | - |
| `CONVERT_MENU_PICKER` | dmenu-style command for the format menu |
| `CONVERT_MENU_LANG` | `en` or `ru` (default: from `LANG`) |


Quality settings (JPEG 92, x264 CRF 23, MP3 VBR q2, …) are plain constants near the top of the script, easy to change.

## Troubleshooting

- **A format I expect is missing.** Run `convert-menu --doctor`. A format appears only if its tool is installed and (for images) your ImageMagick can write it.

- **Nothing happens / no notification.** Install `libnotify` (`notify-send`). Errors are always in `~/.cache/convert-menu.log`.

- **The menu does not show up.** Install one of the menu programs listed above, or set `CONVERT_MENU_PICKER`.

- **Entries do not appear in the file manager.** Restart it (`thunar -q`, `nautilus -q`, `nemo -q`); in Ski enable *Custom actions*; on older Plasma 5 versions service menus may live in `~/.local/share/kservices5/ServiceMenus/` (copy `convert-menu.desktop` there).

- **Image → PDF fails on Debian/Ubuntu.** ImageMagick's `policy.xml` may forbid PDF; edit `/etc/ImageMagick-6/policy.xml` (or `-7`) if you want it.

- **LibreOffice conversions are slow the first time.** It creates its own profile in `/tmp` (so it also works while LibreOffice is open).

## Limitations

- PDF → image converts the first page only; PDF → docx is not supported.

- Layout of office documents can differ slightly after conversion (LibreOffice renders them).

- Video conversion re-encodes and can take a while; lossy → lossy conversions lose quality.

- No archives, no OCR, no batch settings dialog. Pull requests welcome.

## How it works

`convert-menu` looks at the extension of the selected files, builds the list of target formats from the tools that are installed, asks you (or takes `--to`), and runs the right converter into a hidden temporary file in the same directory. On success the file is renamed to its final name, on failure it is removed, so you never end up with a half-written result.

| Converter | Used for |
| - | - |
| ImageMagick | images |
| ffmpeg | audio, video, animated GIF |
| LibreOffice (headless) | doc/docx/odt/rtf, xls/xlsx/ods/csv, ppt/pptx/odp |
| pandoc | md, html, txt, rst, tex, epub, docx/odt → md |
| poppler | PDF → png/jpg/txt |


## Development

```
sh tests/smoke.sh        # converts generated sample files; tests whose tools are missing are skipped
```

To add a format: put it in the tables at the top of `convert-menu` (source and target lists), and, if it needs special options, in `AUDIO_ARGS` / `VIDEO_ARGS` or the matching `conv_*` function.

## License

MIT, see [LICENSE](file:///home/ray-cosmat/Downloads/convert-menu%20(extracted)/convert-menu/LICENSE).

