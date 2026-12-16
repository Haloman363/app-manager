#!/usr/bin/env bash
# Build dist/App_Manager-x86_64.AppImage. Needs appimagetool and zsyncmake (zsync) on PATH. The result runs on the host's Python, GTK 4 and libadwaita.
# ponytail: GTK is not bundled; bundle it if distros without libadwaita 1.5 must be supported.
set -euo pipefail
command -v appimagetool >/dev/null || { echo "appimagetool not found: https://github.com/AppImage/appimagetool/releases" >&2; exit 1; }
command -v zsyncmake >/dev/null || { echo "zsyncmake not found: install zsync" >&2; exit 1; }
here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
id=io.github.haloman363.AppManager
dir="$(mktemp -d)"
trap 'rm -rf "$dir"' EXIT
chmod 755 "$dir"
mkdir -p "$here/dist"
cp "$here/appmanager.py" "$here/data/$id.svg" "$dir/"
cat > "$dir/AppRun" <<'RUN'
#!/bin/sh
# /usr/bin/python3 on purpose: a brew or pyenv python has no PyGObject
exec /usr/bin/python3 "$APPDIR/appmanager.py" "$@"
RUN
chmod +x "$dir/AppRun"
cat > "$dir/$id.desktop" <<DESKTOP
[Desktop Entry]
Type=Application
Name=App Manager
Comment=View and uninstall installed apps
Exec=AppRun
Icon=$id
Categories=System;PackageManager;
Terminal=false
X-AppImage-Version=$(python3 "$here/appmanager.py" --version | awk '{print $NF}')
DESKTOP
# the update source is embedded in the AppImage; releases must carry the .zsync file too. cd: zsyncmake writes to the current folder
cd "$here/dist"
ARCH=x86_64 appimagetool -u "gh-releases-zsync|Haloman363|app-manager|latest|App_Manager-x86_64.AppImage.zsync" "$dir" App_Manager-x86_64.AppImage
