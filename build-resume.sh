#!/usr/bin/env bash
# 简历两份都是 HTML 打印版：改 resume-zh.html / resume-en.html 后跑这个，别手工改 PDF。
set -euo pipefail
cd "$(dirname "$0")"
for pair in "resume-zh.html:resume.pdf" "resume-en.html:resume-en.pdf"; do
  src="${pair%%:*}"; out="${pair##*:}"
  chromium --headless --disable-gpu --no-sandbox --no-pdf-header-footer \
    --virtual-time-budget=6000 --print-to-pdf="$out" "$src"
  echo "$out: $(pdfinfo "$out" | awk '/Pages/{print $2}') 页"
done
