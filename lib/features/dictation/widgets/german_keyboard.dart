/// 听写输入框的德语原生键盘设置：支持 ä/ö/ü/ß，并关闭联想与自动纠错。
library;

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../services/keyboard_input_source.dart';

/// 提示输入法使用德语键盘，是否采纳由输入法决定。
const List<Locale> kGermanHintLocales = [Locale('de')];

/// 听写输入框统一使用德语原生键盘（含 ä/ö/ü/ß），不启用联想 / 纠错。
///
/// - Android / iOS：text 键盘配合德语 locale 提示，系统会给出带变音字母的原生键盘；
/// - 桌面端：键盘类型不影响输入法，由 [GermanInputScope] 切换。
({TextInputType keyboardType, bool enableSuggestions})
get germanKeyboardConfig =>
    (keyboardType: TextInputType.text, enableSuggestions: false);

/// 其中的输入框获得焦点时切到德语输入法，全部失去焦点后恢复原来的输入法。
class GermanInputScope extends StatefulWidget {
  const GermanInputScope({super.key, required this.child});

  final Widget child;

  @override
  State<GermanInputScope> createState() => _GermanInputScopeState();
}

class _GermanInputScopeState extends State<GermanInputScope> {
  bool _isActive = false;

  void _setActive(bool isActive) {
    if (_isActive == isActive) return;
    _isActive = isActive;
    unawaited(
      isActive ? requestGermanInputSource() : releaseGermanInputSource(),
    );
  }

  @override
  void dispose() {
    _setActive(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onFocusChange: _setActive,
    child: widget.child,
  );
}
