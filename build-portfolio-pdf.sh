#!/usr/bin/env bash
# 作品集 PDF 就是首页的打印版：改完 index.html 跑这个重新出，别再用 pymupdf 手工改数字。
# 依赖：chromium、poppler-utils(pdfinfo)。
set -euo pipefail
cd "$(dirname "$0")"
chromium --headless --disable-gpu --no-sandbox \
  --window-size=1280,900 --no-pdf-header-footer --virtual-time-budget=10000 \
  --print-to-pdf=portfolio-2026-12.pdf index.html
pdfinfo portfolio-2026-12.pdf | grep -E "Pages|Page size"
echo "出完了。抽查：第 1 页统计格数字应与 index.html 的 stats 一致，末页为联系页。"
