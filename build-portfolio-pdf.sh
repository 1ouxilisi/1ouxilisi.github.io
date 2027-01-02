#!/usr/bin/env bash
# 作品集 PDF 都是对应 HTML 的打印版：改完 HTML 跑这个重新出，别用 pymupdf 手工改数字。
# 依赖：chromium / Chrome / Edge 任一个（Windows 上装了 Edge 就能跑）。
set -euo pipefail
cd "$(dirname "$0")"

# 1) 找一个可用的浏览器
BROWSER="${BROWSER:-}"
if [ -z "$BROWSER" ]; then
  for c in chromium chromium-browser google-chrome \
           "/c/Program Files/Google/Chrome/Application/chrome.exe" \
           "/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"; do
    if command -v "$c" >/dev/null 2>&1; then BROWSER="$c"; break; fi
    if [ -x "$c" ]; then BROWSER="$c"; break; fi
  done
fi
[ -n "$BROWSER" ] || { echo "没有 chromium / Chrome / Edge，装一个再跑"; exit 1; }
echo "browser: $BROWSER"

# 2) 打印一份 HTML 到 PDF
print_html () {  # $1=源 html  $2=输出 pdf
  local tmp=".print-tmp-$$.html"
  # 打印版用 PNG 母版：浏览器把 webp 嵌进 PDF 会明显变大（3.8MB vs 2.4MB）。
  sed 's/\.webp"/\.png"/g' "$1" > "$tmp"
  "$BROWSER" --headless=new --disable-gpu --no-sandbox --no-first-run \
    --no-default-browser-check --user-data-dir="${TMPDIR:-/tmp}/pdf-profile-$$" \
    --window-size=1280,900 --no-pdf-header-footer --virtual-time-budget=15000 \
    --print-to-pdf="$2" "file://$(pwd)/$tmp" >/dev/null 2>&1
  rm -f "$tmp"
  echo "ok: $2 ($(du -h "$2" | cut -f1))"
}

# 3) 两份都出
print_html index.html portfolio-2026-12.pdf
print_html portfolio-links.html portfolio-links.pdf
print_html ai-video.html ai-video.pdf
print_html ai-video-en.html ai-video-en.pdf

echo "抽查：第 1 页统计格数字应与 index.html 的 stats 一致；目录不能挤到第 2 页；"
echo "     portfolio-2026-12.pdf 应为 7 页，portfolio-links.pdf 应为 3 页，两份 ai-video PDF 各 4 页。"