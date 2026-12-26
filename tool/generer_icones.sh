#!/usr/bin/env bash
# Génère les icônes iOS et Android depuis assets/brand/icon-1024.png (macOS, via sips).
# Usage : ./tool/generer_icones.sh  (depuis la racine du projet)
set -euo pipefail

SRC="assets/brand/icon-1024.png"
# Calque Android : symbole plus petit, car le launcher rogne les bords.
SRC_ANDROID="assets/brand/icon-android-1024.png"
[[ -f "$SRC" && -f "$SRC_ANDROID" ]] || { echo "Introuvable : $SRC ou $SRC_ANDROID" >&2; exit 1; }
command -v sips >/dev/null || { echo "sips requis (macOS)" >&2; exit 1; }

redim() { # $1 = taille en px, $2 = fichier de sortie, $3 = source (facultatif)
  sips -s format png -z "$1" "$1" "${3:-$SRC}" --out "$2" >/dev/null
}

# --- iOS : chaque fichier de l'appiconset est régénéré à sa taille actuelle.
IOS_DIR="ios/Runner/Assets.xcassets/AppIcon.appiconset"
for f in "$IOS_DIR"/*.png; do
  taille=$(sips -g pixelWidth "$f" | awk '/pixelWidth/ {print $2}')
  redim "$taille" "$f"
done
# Apple refuse le canal alpha sur l'icône App Store.
sips -s format jpeg "$IOS_DIR/Icon-App-1024x1024@1x.png" --out /tmp/sira-icon.jpg >/dev/null
sips -s format png /tmp/sira-icon.jpg --out "$IOS_DIR/Icon-App-1024x1024@1x.png" >/dev/null
rm -f /tmp/sira-icon.jpg
echo "iOS : $(ls "$IOS_DIR"/*.png | wc -l | tr -d ' ') icônes"

# --- Android : icône classique (48 dp) + adaptive icon (calque 108 dp).
RES="android/app/src/main/res"
for d in mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4; do
  nom=${d%%:*}; f=${d##*:}
  legacy=$(awk "BEGIN {print int(48 * $f)}")
  calque=$(awk "BEGIN {print int(108 * $f)}")
  mkdir -p "$RES/mipmap-$nom" "$RES/drawable-$nom"
  redim "$legacy" "$RES/mipmap-$nom/ic_launcher.png"
  redim "$calque" "$RES/drawable-$nom/ic_launcher_foreground.png" "$SRC_ANDROID"
done

mkdir -p "$RES/mipmap-anydpi-v26" "$RES/values"
cat > "$RES/mipmap-anydpi-v26/ic_launcher.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<!-- Le masque du launcher rogne les bords : le symbole tient dans la zone sûre du calque. -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/ic_launcher_background"/>
  <foreground android:drawable="@drawable/ic_launcher_foreground"/>
</adaptive-icon>
XML
cat > "$RES/values/ic_launcher_background.xml" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <color name="ic_launcher_background">#FFFFFF</color>
</resources>
XML
echo "Android : mipmaps + adaptive icon"
