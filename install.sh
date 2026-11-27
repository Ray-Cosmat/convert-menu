#!/bin/sh
# convert-menu installer.
#
#   ./install.sh                  copy the script to ~/.local/bin and add right-click entries
#                                 for every detected file manager
#   ./install.sh --deps           also install the converters via your package manager
#   ./install.sh --no-integrate   only copy the script
#   ./install.sh --integrate ski,thunar   choose file managers explicitly
#   ./install.sh --picker         one "Convert…" entry with a format menu (Ski, Thunar)
#   ./install.sh --prefix /usr/local      install somewhere else (may need sudo)
#   ./install.sh -y               do not ask before installing packages
set -eu

PREFIX="${PREFIX:-$HOME/.local}"
DEPS=0; YES=0; PICKER=""; INTEGRATE="auto"
HERE=$(cd "$(dirname "$0")" && pwd)

while [ $# -gt 0 ]; do
    case "$1" in
        --deps) DEPS=1 ;;
        -y|--yes) YES=1 ;;
        --picker) PICKER="--picker" ;;
        --no-integrate) INTEGRATE="" ;;
        --integrate) INTEGRATE="${2:?--integrate needs a value}"; shift ;;
        --prefix) PREFIX="${2:?--prefix needs a value}"; shift ;;
        -h|--help) sed -n '2,12p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
        *) echo "unknown option: $1" >&2; exit 2 ;;
    esac
    shift
done

need_python() {
    command -v python3 >/dev/null 2>&1 || { echo "python3 is required (>= 3.9)" >&2; exit 1; }
    python3 -c 'import sys; sys.exit(0 if sys.version_info >= (3, 9) else 1)' \
        || { echo "Python 3.9 or newer is required" >&2; exit 1; }
}

have_picker() {
    for p in wofi fuzzel rofi bemenu dmenu zenity kdialog yad; do
        command -v "$p" >/dev/null 2>&1 && return 0
    done
    return 1
}

install_deps() {
    if command -v pacman >/dev/null 2>&1; then
        cmd="pacman -S --needed"
        pkgs="ffmpeg imagemagick libheif librsvg libreoffice-fresh pandoc-cli poppler libnotify"
    elif command -v apt-get >/dev/null 2>&1; then
        cmd="apt-get install -y"
        pkgs="ffmpeg imagemagick libreoffice-writer libreoffice-calc libreoffice-impress pandoc poppler-utils libnotify-bin"
    elif command -v dnf >/dev/null 2>&1; then
        cmd="dnf install -y"
        pkgs="ffmpeg-free ImageMagick libheif libreoffice-writer libreoffice-calc libreoffice-impress pandoc poppler-utils libnotify"
        echo "note: Fedora's ffmpeg-free has limited codecs; enable RPM Fusion and install 'ffmpeg' for mp3/h264."
    elif command -v zypper >/dev/null 2>&1; then
        cmd="zypper install -y"
        pkgs="ffmpeg ImageMagick libreoffice-writer libreoffice-calc libreoffice-impress pandoc-cli poppler-tools libnotify-tools"
    elif command -v xbps-install >/dev/null 2>&1; then
        cmd="xbps-install -S"
        pkgs="ffmpeg ImageMagick libreoffice pandoc poppler-utils libnotify"
    elif command -v apk >/dev/null 2>&1; then
        cmd="apk add"
        pkgs="ffmpeg imagemagick libreoffice pandoc poppler-utils libnotify"
    else
        echo "No supported package manager found. See the README for the list of dependencies." >&2
        return 0
    fi
    have_picker || pkgs="$pkgs zenity"
    sudo_cmd=""
    [ "$(id -u)" -ne 0 ] && sudo_cmd="sudo"
    echo "Will run: $sudo_cmd $cmd $pkgs"
    if [ "$YES" -ne 1 ]; then
        printf "Continue? [y/N] "; read -r ans
        case "$ans" in y|Y|yes|YES) ;; *) echo "skipped"; return 0 ;; esac
    fi
    # shellcheck disable=SC2086
    $sudo_cmd $cmd $pkgs
}

need_python
[ "$DEPS" -eq 1 ] && install_deps

mkdir -p "$PREFIX/bin"
install -m 755 "$HERE/convert-menu" "$PREFIX/bin/convert-menu"
echo "Installed: $PREFIX/bin/convert-menu"
case ":$PATH:" in
    *":$PREFIX/bin:"*) ;;
    *) echo "warning: $PREFIX/bin is not in your PATH (the file manager entries use the full path, so they still work)" ;;
esac

if [ -n "$INTEGRATE" ]; then
    # shellcheck disable=SC2086
    "$PREFIX/bin/convert-menu" --integrate "$INTEGRATE" $PICKER || true
fi
echo
"$PREFIX/bin/convert-menu" --doctor
