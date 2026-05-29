#!/bin/bash
#
# Velocity test-lab launcher
# ---------------------------
# Starts every available Velocity build on this Mac so you can test
# cross-device discovery + transfer on your local Wi-Fi:
#
#   1. Velocity.app (native macOS)
#   2. iOS Simulator + Velocity iOS
#   3. Android emulator + Velocity APK
#   4. Flutter Web at http://localhost:8080
#
# Usage:
#   ./test-lab.sh start    — bring everything up
#   ./test-lab.sh stop     — bring everything down
#   ./test-lab.sh status   — show what's running
#

set -u
cd "$(dirname "$0")/.."
PROJECT="$(pwd)"

export ANDROID_HOME=/opt/homebrew/share/android-commandlinetools
export JAVA_HOME=/opt/homebrew/opt/openjdk@17
export PATH="$JAVA_HOME/bin:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$PATH"

MAC_APP="$PROJECT/app/build/macos/Build/Products/Release/Velocity.app"
WEB_DIR="$PROJECT/app/build/web"
WEB_PORT=8080
APK="$PROJECT/app/build/app/outputs/flutter-apk/app-release.apk"
IOS_APP="$PROJECT/app/build/ios/iphonesimulator/Runner.app"
IOS_SIM_DEVICE="iPhone 17 Pro"
ANDROID_AVD="VelocityPixel"
WEB_PID_FILE="/tmp/velocity-web-server.pid"

# Color helpers
RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; CYAN=$'\e[36m'; BOLD=$'\e[1m'; DIM=$'\e[2m'; RST=$'\e[0m'

header() { printf "\n${BOLD}${CYAN}== %s ==${RST}\n" "$1"; }
ok()     { printf "${GREEN}✓${RST} %s\n" "$1"; }
warn()   { printf "${YELLOW}!${RST} %s\n" "$1"; }
fail()   { printf "${RED}✗${RST} %s\n" "$1"; }
info()   { printf "${DIM}·${RST} %s\n" "$1"; }

start_mac() {
  header "macOS Velocity"
  if [ ! -d "$MAC_APP" ]; then
    fail "Velocity.app not built — $MAC_APP missing"
    return 1
  fi
  if pgrep -fl "$MAC_APP/Contents/MacOS/Velocity" >/dev/null; then
    ok "already running"
  else
    open "$MAC_APP"
    sleep 1
    ok "launched"
  fi
}

stop_mac() {
  header "macOS Velocity"
  if pgrep -fl Velocity.app >/dev/null; then
    pkill -f "$MAC_APP/Contents/MacOS/Velocity" 2>/dev/null
    sleep 1
    ok "stopped"
  else
    info "not running"
  fi
}

start_web() {
  header "Flutter Web (localhost:$WEB_PORT)"
  if [ ! -d "$WEB_DIR" ]; then
    fail "web build missing — run: cd app && fvm flutter build web"
    return 1
  fi
  if [ -f "$WEB_PID_FILE" ] && kill -0 "$(cat $WEB_PID_FILE)" 2>/dev/null; then
    ok "already serving on port $WEB_PORT (pid $(cat $WEB_PID_FILE))"
  else
    ( cd "$WEB_DIR" && python3 -m http.server "$WEB_PORT" >/dev/null 2>&1 & echo $! > "$WEB_PID_FILE" )
    sleep 1
    ok "serving on http://localhost:$WEB_PORT (pid $(cat $WEB_PID_FILE))"
    warn "Flutter Web currently blank-renders at runtime — Mac/iOS/Android remain the working test surface"
  fi
}

stop_web() {
  header "Flutter Web"
  if [ -f "$WEB_PID_FILE" ] && kill -0 "$(cat $WEB_PID_FILE)" 2>/dev/null; then
    kill "$(cat $WEB_PID_FILE)" 2>/dev/null
    rm -f "$WEB_PID_FILE"
    ok "stopped"
  else
    info "not running"
  fi
  # safety net for orphaned servers on the same port
  pkill -f "python3 -m http.server $WEB_PORT" 2>/dev/null
}

start_ios() {
  header "iOS Simulator + Velocity"
  # boot simulator
  local booted
  booted=$(xcrun simctl list devices booted | grep -c "$IOS_SIM_DEVICE" || true)
  if [ "$booted" = "0" ]; then
    xcrun simctl boot "$IOS_SIM_DEVICE" 2>/dev/null || true
    sleep 2
  fi
  open -a Simulator
  ok "iPhone 17 Pro simulator booted"

  # install + launch app if built
  if [ ! -d "$IOS_APP" ]; then
    warn "iOS build missing — run: cd app && fvm flutter build ios --simulator --no-codesign"
    info "Simulator is up; install Velocity manually when build is ready"
    return 0
  fi
  xcrun simctl install booted "$IOS_APP" 2>&1 | tail -2
  xcrun simctl launch booted com.nexxbase.velocity 2>&1 | tail -2 || true
  ok "Velocity installed and launched on iPhone 17 Pro sim"
}

stop_ios() {
  header "iOS Simulator"
  if pgrep -fl Simulator.app >/dev/null; then
    osascript -e 'tell application "Simulator" to quit' 2>/dev/null
    sleep 1
    ok "stopped"
  else
    info "not running"
  fi
}

start_android() {
  header "Android emulator + Velocity"

  # check tooling
  if ! command -v emulator >/dev/null 2>&1; then
    fail "emulator binary not on PATH — Android SDK may not be installed"
    return 1
  fi
  # check AVD exists
  if ! avdmanager list avd 2>/dev/null | grep -q "Name: $ANDROID_AVD"; then
    warn "AVD '$ANDROID_AVD' not found — re-create with:"
    info "  echo no | avdmanager create avd -n $ANDROID_AVD -k 'system-images;android-34;google_apis;arm64-v8a' -d pixel_7"
    return 1
  fi

  # boot emulator if not running
  if ! pgrep -fl "qemu-system-aarch64" >/dev/null; then
    nohup emulator -avd "$ANDROID_AVD" -no-snapshot-save > /tmp/velocity-android-emu.log 2>&1 &
    info "emulator booting (this takes ~30-60s the first time)"
    # wait for adb to see it
    for i in $(seq 1 60); do
      if adb devices | grep -q "emulator-.*device$"; then
        ok "emulator online"
        break
      fi
      sleep 2
    done
  else
    ok "emulator already running"
  fi

  # install APK if built
  if [ ! -f "$APK" ]; then
    warn "APK missing — run: cd app && fvm flutter build apk --release"
    return 0
  fi
  adb install -r "$APK" 2>&1 | tail -2
  adb shell monkey -p com.nexxbase.velocity -c android.intent.category.LAUNCHER 1 2>&1 | tail -1
  ok "Velocity installed and launched on Android emulator"
}

stop_android() {
  header "Android emulator"
  if pgrep -fl "qemu-system-aarch64" >/dev/null; then
    adb emu kill 2>/dev/null || true
    sleep 2
    pkill -f "qemu-system-aarch64" 2>/dev/null || true
    ok "stopped"
  else
    info "not running"
  fi
}

status() {
  header "Velocity Test Lab Status"

  # Mac
  if pgrep -fl Velocity.app >/dev/null; then
    ok "macOS: Velocity.app running"
  else
    info "macOS: stopped"
  fi

  # Web
  if [ -f "$WEB_PID_FILE" ] && kill -0 "$(cat $WEB_PID_FILE)" 2>/dev/null; then
    ok "Web: http://localhost:$WEB_PORT (pid $(cat $WEB_PID_FILE))"
  else
    info "Web: stopped"
  fi

  # iOS
  if pgrep -fl Simulator.app >/dev/null; then
    local ios_status="iOS Simulator booted"
    if xcrun simctl listapps booted 2>/dev/null | grep -q "com.nexxbase.velocity"; then
      ios_status="$ios_status, Velocity installed"
    fi
    ok "$ios_status"
  else
    info "iOS: stopped"
  fi

  # Android
  if pgrep -fl "qemu-system-aarch64" >/dev/null; then
    local pkg_check=""
    if command -v adb >/dev/null 2>&1 && adb shell pm list packages 2>/dev/null | grep -q com.nexxbase.velocity; then
      pkg_check=" (Velocity installed)"
    fi
    ok "Android: emulator running$pkg_check"
  else
    info "Android: stopped"
  fi

  echo ""
  info "Try sending a file from any running instance — they should discover each other on your local network."
}

case "${1:-start}" in
  start)
    start_mac
    start_web
    start_ios
    start_android
    echo ""
    header "Lab ready"
    status
    ;;
  stop)
    stop_mac
    stop_web
    stop_ios
    stop_android
    echo ""
    header "All stopped"
    ;;
  status)
    status
    ;;
  *)
    echo "Usage: $0 {start|stop|status}"
    exit 1
    ;;
esac
