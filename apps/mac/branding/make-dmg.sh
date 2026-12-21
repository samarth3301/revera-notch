#!/bin/sh
# Package a staging folder into a laid-out, compressed Revera.dmg.
set -eu

STAGE="$1"
OUT="$2"
VOL="Revera"
RW="$(dirname "$OUT")/rw.dmg"
SIZE=$(( $(du -sm "$STAGE" | cut -f1) + 60 ))

rm -f "$RW" "$OUT"
hdiutil create -volname "$VOL" -srcfolder "$STAGE" -fs HFS+ -format UDRW -size "${SIZE}m" -ov "$RW" >/dev/null
hdiutil attach "$RW" -noautoopen -quiet
i=0; while [ ! -d "/Volumes/$VOL" ] && [ "$i" -lt 20 ]; do sleep 0.3; i=$((i + 1)); done

# Best-effort: without Apple Events (e.g. CI) the DMG still ships, just unstyled.
osascript <<EOF || echo "warning: Finder layout skipped"
tell application "Finder"
  tell disk "$VOL"
    open
    set current view of container window to icon view
    set toolbar visible of container window to false
    set statusbar visible of container window to false
    set the bounds of container window to {200, 150, 840, 550}
    set opts to the icon view options of container window
    set arrangement of opts to not arranged
    set icon size of opts to 112
    set text size of opts to 12
    set background picture of opts to file ".background:background.tiff"
    set position of item "Revera.app" of container window to {160, 190}
    set position of item "Applications" of container window to {480, 190}
    update without registering applications
    delay 1
    close
  end tell
end tell
EOF

sync
hdiutil detach "/Volumes/$VOL" -quiet
hdiutil convert "$RW" -format ULMO -ov -o "$OUT" >/dev/null
rm -f "$RW"
echo "built $OUT"
