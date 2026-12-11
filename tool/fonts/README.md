# PDF / 分享图中文字体说明

`NotoSansSC-Regular.ttf` 是 **GB2312 子集**（2.47 MB），由完整 Noto Sans SC
（10.6 MB）子集化而来，覆盖：

- ASCII 与 Latin-1（德语 ä/ö/ü/ß 等变音）
- CJK 标点、全角符号、常用箭头/勾叉
- GB2312 全部 6763 个汉字

**验证口径**：`lib/l10n/*.arb` 全部文案与 `assets/demo/*.srt` 的高于 U+007F
字符逐个比对，CJK 缺失数为 0；泰文（原完整字体同样不含）不构成回退。

## 重新生成

```bash
bash tool/subset_pdf_font.sh
```

完整字体留在 `tool/fonts/NotoSansSC-Regular-full.ttf`，只用于重新生成，
不在 `pubspec.yaml` 的 assets 列表里，不会进安装包。

## 已知边界

导出内容若出现 GB2312 以外的生僻字（如「𠮷」、扩展 A/B 区汉字），会渲染为
豆腐块。本 App 导出的是译文与学习记录，正常使用触不到；若确有需要，可在
`tool/subset_pdf_font.sh` 里把字符集换成 GBK 或全字库（体积 7.7 MB / 10.6 MB）。
