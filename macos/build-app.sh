#!/bin/zsh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_DIR="${1:-$SCRIPT_DIR/dist}"
BUILD_OUT="$OUT_DIR/cli"
APP="$OUT_DIR/Steamless.app"
DOTNET="${DOTNET:-/usr/local/share/dotnet/dotnet}"
if [ ! -x "$DOTNET" ]; then
  DOTNET="$(command -v dotnet)"
fi

"$DOTNET" build "$SCRIPT_DIR/Steamless.CLI.csproj" -c Release -o "$BUILD_OUT"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp -R "$BUILD_OUT/." "$APP/Contents/Resources/"

cat > "$APP/Contents/Info.plist" << 'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>Steamless</string>
  <key>CFBundleDisplayName</key><string>Steamless</string>
  <key>CFBundleIdentifier</key><string>com.atom0s.steamless.cli</string>
  <key>CFBundleVersion</key><string>3.1.0.5</string>
  <key>CFBundleShortVersionString</key><string>3.1.0.5</string>
  <key>CFBundleExecutable</key><string>Steamless</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>LSMinimumSystemVersion</key><string>11.0</string>
</dict>
</plist>
PLIST

cat > "$APP/Contents/MacOS/Steamless" << 'SH'
#!/bin/zsh
set -e
DIR="$(cd "$(dirname "$0")/../Resources" && pwd)"
DOTNET="/usr/local/share/dotnet/dotnet"
if [ ! -x "$DOTNET" ]; then DOTNET="$(command -v dotnet || true)"; fi
if [ -z "$DOTNET" ]; then
  osascript -e 'display alert "Steamless" message "dotnet runtime not found. Install .NET 10+ from https://dotnet.microsoft.com/download"' >/dev/null 2>&1 || true
  echo "dotnet not found" >&2
  exit 1
fi
# When double-clicked with no args, show usage in Terminal.
if [ $# -eq 0 ] && [ -t 0 ]; then
  exec "$DOTNET" "$DIR/Steamless.CLI.dll" --help
fi
if [ $# -eq 0 ]; then
  # Open Terminal with help
  osascript <<OSA >/dev/null 2>&1 || true
tell application "Terminal"
  activate
  do script "'$DOTNET' '$DIR/Steamless.CLI.dll' --help; echo; echo 'Usage: drag a .exe onto this window or run:'; echo '  \"$DOTNET\" \"$DIR/Steamless.CLI.dll\" --keepbind --keepstub /path/to/game.exe'"
end tell
OSA
  exit 0
fi
exec "$DOTNET" "$DIR/Steamless.CLI.dll" "$@"
SH
chmod +x "$APP/Contents/MacOS/Steamless"

echo "Built $APP"
