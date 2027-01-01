/// 兼容旧的导入路径；听写输入已统一为德语原生键盘，新代码请直接使用
/// `german_keyboard.dart` 中的 [germanKeyboardConfig]、[kGermanHintLocales]
/// 与 [GermanInputScope]。
library;

import 'dart:ui' show Locale;

import 'package:flutter/services.dart' show TextInputType;

import 'german_keyboard.dart';

export 'german_keyboard.dart';

@Deprecated('听写输入已改用德语键盘，请使用 germanKeyboardConfig')
({TextInputType keyboardType, bool enableSuggestions})
get englishKeyboardConfig => germanKeyboardConfig;

@Deprecated('听写输入已改用德语键盘，请使用 kGermanHintLocales')
const List<Locale> kEnglishHintLocales = kGermanHintLocales;

@Deprecated('听写输入已改用德语键盘，请使用 GermanInputScope')
class EnglishInputScope extends GermanInputScope {
  const EnglishInputScope({super.key, required super.child});
}
