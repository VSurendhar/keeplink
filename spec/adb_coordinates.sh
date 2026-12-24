#!/usr/bin/env bash
# Cached screen coordinates and adb helpers for testing Keep Links on a device.
# Usage (Git Bash, from the project root):  source spec/adb_coordinates.sh
#
# Captured on a moto g04s, Android 14, 720x1612 screen. Re-capture with `ui_dump`
# if the layout, the font size or the device changes.

export MSYS_NO_PATHCONV=1
PKG=com.voiddevelopers.keep_links

# Bottom navigation
NAV_HOME="150 1444"
NAV_FOLDERS="290 1444"
NAV_SETTINGS="430 1444"
NAV_DEVELOPER="570 1444"

# Home page
HOME_TRASH="663 128"

# Settings page
SET_PRIVACY="360 349"
SET_EXPORT="360 489"
SET_IMPORT="360 629"
SET_ERASE="360 774"

# Export dialog
EXPORT_CANCEL="376 838"
EXPORT_CONFIRM="506 838"

# Erase All Data dialog
ERASE_CANCEL="403 917"
ERASE_CONFIRM="549 917"

# System file picker (file rows move, so tap them by name with `tap_text`)
PICKER_SEARCH="594 121"
PICKER_ROOTS="49 121"
PICKER_VIEW_TOGGLE="636 383"

tap() { adb shell input tap $1; }
back() { adb shell input keyevent BACK; }

# Starts the app and waits until the home page is drawn.
launch() {
  # `am start`, not `monkey`: monkey turns auto-rotate on, and the coordinates
  # below are for portrait.
  adb shell am start -n $PKG/.MainActivity >/dev/null 2>&1
  for _ in $(seq 15); do
    ui_dump | grep -q "Keep Links" && { sleep 2; return 0; }
    sleep 1
  done
  echo "app did not come up" >&2
  return 1
}
stop_app() { adb shell am force-stop $PKG; }

# Prints every labelled node as: label|[left,top][right,bottom]
ui_dump() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb exec-out cat /sdcard/ui.xml | sed 's/></>\n</g' |
    grep -E '(content-desc|text)="[^"]+"' |
    sed -E 's/.*text="([^"]*)".*content-desc="([^"]*)".*bounds="([^"]*)".*/\1\2|\3/'
}

# Taps the centre of the first node whose label starts with $1.
tap_text() {
  local bounds
  bounds=$(ui_dump | T="$1" awk 'index($0, ENVIRON["T"]) == 1' | head -1 | sed 's/.*|//')
  [ -z "$bounds" ] && { echo "not on screen: $1" >&2; return 1; }
  set -- $(echo "$bounds" | tr -c '0-9' ' ')
  adb shell input tap $((($1 + $3) / 2)) $((($2 + $4) / 2))
}

shot() { adb exec-out screencap -p >"$1"; }

# Copies the app's database off the phone (debug builds only).
pull_db() { adb exec-out run-as $PKG cat databases/keep_links_db.db >"$1"; }
