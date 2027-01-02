#!/usr/bin/env bash
# 简历两份都是 HTML 打印版：改 resume-zh.html / resume-en.html 后跑这个，别手工改 PDF。
set -euo pipefail
cd "$(dirname "$0")"

BROWSER="${BROWSER:-}"
if [ -z "$BROWSER" ]; then
  for c in chromium chromium-browser google-chrome google-chrome-stable \
           "/c/Program Files/Google/Chrome/Application/chrome.exe" \
           "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; do
    if command -v "$c" >/dev/null 2>&1; then BROWSER="$c"; break; fi
    if [ -x "$c" ]; then BROWSER="$c"; break; fi
  done
fi
[ -n "$BROWSER" ] || { echo "没有 chromium / Chrome / Edge，装一个再跑"; exit 1; }
echo "browser: $BROWSER"

for pair in "resume-zh.html:resume.pdf" "resume-en.html:resume-en.pdf"; do
  src="${pair%%:*}"; out="${pair##*:}"
  "$BROWSER" --headless=new --disable-gpu --no-sandbox --no-first-run \
    --no-default-browser-check --user-data-dir="${TMPDIR:-/tmp}/resume-pdf-profile-$$" \
    --window-size=1280,900 --no-pdf-header-footer --virtual-time-budget=15000 \
    --print-to-pdf="$out" "file://$(pwd)/$src" >/dev/null 2>&1
  if command -v pdfinfo >/dev/null 2>&1; then
    echo "$out: $(pdfinfo "$out" | awk '/Pages/{print $2}') 页"
  else
    echo "$out: $(du -h "$out" | cut -f1)"
  fi
done
