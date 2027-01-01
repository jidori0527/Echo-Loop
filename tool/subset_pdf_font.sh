#!/usr/bin/env bash
# 重新生成 assets/fonts/pdf/NotoSansSC-Regular.ttf（GB2312 子集）。
#
# 为什么不直接打包完整 Noto Sans SC：完整版 10.6 MB，PDF 导出与每日打卡分享图
# 只用它渲染中文字形，整包进包等于把一个 CJK 全字库塞进安装包。GB2312 子集
# （6763 个汉字 + 拉丁 + 全角标点 + 常用符号）覆盖本 App 全部中文文案与导出
# 内容，体积 2.47 MB。
#
# 完整字体留在 tool/fonts/NotoSansSC-Regular-full.ttf：它只用于重新生成子集，
# 不在 pubspec 的 assets 里，不会被打进安装包。
#
# 用法：bash tool/subset_pdf_font.sh
set -euo pipefail

cd "$(dirname "$0")/.."

FULL="tool/fonts/NotoSansSC-Regular-full.ttf"
OUT="assets/fonts/pdf/NotoSansSC-Regular.ttf"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

[ -f "$FULL" ] || { echo "missing $FULL" >&2; exit 1; }

# fonttools 走 uv 隔离环境，避免污染系统 Python。
uv venv "$WORK/venv" -q
uv pip install --python "$WORK/venv/bin/python" fonttools brotli -q

"$WORK/venv/bin/python" - "$FULL" "$OUT" <<'PY'
import subprocess, sys, os
src, out = sys.argv[1], sys.argv[2]
chars = set(chr(c) for c in range(0x20, 0x7F))      # ASCII
chars |= set(chr(c) for c in range(0xA0, 0x100))    # Latin-1（德语变音）
chars |= set(chr(c) for c in range(0x3000, 0x3040)) # CJK 标点
chars |= set(chr(c) for c in range(0xFF00, 0xFFF0)) # 全角
chars |= set('äöüÄÖÜß€–—„“”‚‘’…•→←↑↓✓✗★☆')
for a in range(0xA1, 0xF8):                          # GB2312 汉字与符号区
    for b in range(0xA1, 0xFF):
        try:
            chars.add(bytes([a, b]).decode('gb2312'))
        except Exception:
            pass
text = ''.join(sorted(chars))
tmp = out + '.chars.txt'
with open(tmp, 'w', encoding='utf-8') as f:
    f.write(text)
subprocess.run([
    sys.executable, '-m', 'fontTools.subset', src,
    '--text-file=' + tmp, '--output-file=' + out,
    '--layout-features=*', '--glyph-names', '--symbol-cmap',
    '--legacy-cmap', '--notdef-glyph', '--notdef-outline',
    '--recommended-glyphs',
], check=True)
os.unlink(tmp)
print(f'subset {len(chars)} chars -> {out} ({os.path.getsize(out)/1e6:.2f} MB)')
PY
