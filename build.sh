#!/usr/bin/env bash
# NazoGame 构建：混淆 js/game.js → js/game.min.js，并替换所有 HTML 的引用
set -euo pipefail

SRC="js/game.js"
OUT="js/game.min.js"

echo "→ 混淆 $SRC …"
npx --yes javascript-obfuscator "$SRC" \
  --output "$OUT" \
  --compact true \
  --control-flow-flattening true \
  --control-flow-flattening-threshold 0.85 \
  --dead-code-injection true \
  --dead-code-injection-threshold 0.4 \
  --string-array true \
  --string-array-encoding base64 \
  --string-array-threshold 1 \
  --string-array-rotate true \
  --string-array-shuffle true \
  --string-array-index-shift true \
  --identifier-names-generator hexadecimal \
  --rename-globals false \
  --self-defending true \
  --disable-console-output false

echo "→ 替换 HTML 中的 script 引用 …"
sed -i.bak 's|src="js/game\.js"|src="js/game.min.js"|g' *.html
rm -f *.html.bak

echo "✔ 构建完成：$OUT，HTML 已指向混淆版"
echo ""
echo "⚠ 提醒："
echo "  1. NEXT_TABLE 是 answer 关卡的唯一入口，泄露即全线失守"
echo "  2. noanswer 关卡 HTML 里只有 data-next-enc 密文，单文件泄露只影响这一关"
echo "  3. 浏览器地址栏在跳转瞬间必然显示目标 URL，纯前端无法隐藏"