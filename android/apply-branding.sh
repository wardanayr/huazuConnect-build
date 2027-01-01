#!/usr/bin/env bash
set -euo pipefail

RUSTDESK_DIR=${1:?usage: apply-branding.sh /path/to/rustdesk}
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ICON="$SCRIPT_DIR/huazuCon.png.b64"
ANDROID="$RUSTDESK_DIR/flutter/android/app"
KOTLIN="$ANDROID/src/main/kotlin"

test -f "$RUSTDESK_DIR/flutter/pubspec.yaml"
test -f "$ICON"
command -v magick >/dev/null

base64 -d "$ICON" > "$RUSTDESK_DIR/huazuCon.png"
mkdir -p "$KOTLIN/online/huazu/huazuconnect"
for f in "$KOTLIN"/com/carriez/flutter_hbb/*.kt; do
  [ "$(basename "$f")" = ffi.kt ] || mv "$f" "$KOTLIN/online/huazu/huazuconnect/"
done
rmdir "$KOTLIN/com/carriez/flutter_hbb"
python3 - "$RUSTDESK_DIR" <<'PY'
from pathlib import Path
import sys
root = Path(sys.argv[1])
for p in (root / "flutter/android/app/src/main/kotlin/online/huazu/huazuconnect").glob("*.kt"):
    s = p.read_text()
    s = s.replace("package com.carriez.flutter_hbb", "package online.huazu.huazuconnect")
    s = s.replace("com.carriez.flutter_hbb.DEBUG_BOOT_COMPLETED", "online.huazu.huazuconnect.DEBUG_BOOT_COMPLETED")
    p.write_text(s)
p = root / "flutter/android/app/src/main/kotlin/ffi.kt"
p.write_text(p.read_text().replace("import com.carriez.flutter_hbb.RdClipboardManager", "import online.huazu.huazuconnect.RdClipboardManager"))
p = root / "flutter/android/app/build.gradle"
p.write_text(p.read_text().replace('namespace "com.carriez.flutter_hbb"', 'namespace "online.huazu.huazuconnect"').replace('applicationId "com.carriez.flutter_hbb"', 'applicationId "online.huazu.huazuconnect"'))
p = root / "flutter/android/app/src/main/AndroidManifest.xml"
s = p.read_text().replace('package="com.carriez.flutter_hbb"', 'package="online.huazu.huazuconnect"')
s = s.replace('com.carriez.flutter_hbb.DEBUG_BOOT_COMPLETED', 'online.huazu.huazuconnect.DEBUG_BOOT_COMPLETED')
s = s.replace('android:label="RustDesk"', 'android:label="@string/app_name"')
s = s.replace('android:label="RustDesk Input"', 'android:label="huazuConnect Input"')
p.write_text(s)
p = root / "src/flutter_ffi.rs"
s = p.read_text()
needle = '    #[cfg(target_os = "android")]\\n    {\\n        // flexi_logger can\\'t work when android_logger initialized.\\n'
insert = '    #[cfg(target_os = "android")]\\n    {\\n        *config::APP_NAME.write().unwrap() = "huazuConnect".to_owned();\\n    }\\n    #[cfg(target_os = "android")]\\n    {\\n        // flexi_logger can\\'t work when android_logger initialized.\\n'
if needle in s:
    p.write_text(s.replace(needle, insert, 1))

p = root / "flutter/android/app/src/main/res/values/strings.xml"
s = p.read_text().replace('<string name="app_name">RustDesk</string>', '<string name="app_name">huazuConnect</string>')
s = s.replace("RustDesk screen sharing", "huazuConnect screen sharing").replace("Keeps the RustDesk remote desktop host", "Keeps the huazuConnect remote desktop host")
p.write_text(s)
for name, old, new in [
    ("BootReceiver.kt", "RustDesk is Open", "huazuConnect is Open"),
    ("MainService.kt", 'DEFAULT_NOTIFY_TITLE = "RustDesk"', 'DEFAULT_NOTIFY_TITLE = "huazuConnect"'),
    ("MainService.kt", 'val channelId = "RustDesk"', 'val channelId = "huazuConnect"'),
    ("MainService.kt", 'val channelName = "RustDesk Service"', 'val channelName = "huazuConnect Service"'),
    ("MainService.kt", 'description = "RustDesk Service Channel"', 'description = "huazuConnect Service Channel"'),
    ("FloatingWindowService.kt", 'translate("Show RustDesk")', 'translate("Show huazuConnect")'),
]:
    p = root / "flutter/android/app/src/main/kotlin/online/huazu/huazuconnect" / name
    p.write_text(p.read_text().replace(old, new))
PY

magick "$RUSTDESK_DIR/huazuCon.png" -resize 1024x1024 -background none -alpha on "$RUSTDESK_DIR/res/icon.png"
for spec in "mdpi 48" "hdpi 72" "xhdpi 96" "xxhdpi 144" "xxxhdpi 192"; do
  set -- $spec
  density=$1
  size=$2
  out="$ANDROID/src/main/res/mipmap-$density/ic_launcher.png"
  magick "$RUSTDESK_DIR/huazuCon.png" -resize "${size}x${size}" -background none -alpha on "$out"
  cp "$out" "$ANDROID/src/main/res/mipmap-$density/ic_launcher_round.png"
  cp "$out" "$ANDROID/src/main/res/mipmap-$density/ic_launcher_foreground.png"
done

echo "huazuConnect Android branding applied to $RUSTDESK_DIR"
