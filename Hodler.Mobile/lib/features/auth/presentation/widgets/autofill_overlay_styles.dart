// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;

import 'package:flutter/material.dart';

bool _stylesInjected = false;

/// Matches the DOM overlay used by the login form so that both surfaces share
/// one set of autofill styles.
const String _overlayCss = r'''
.hodler-credentials {
  position: relative;
  width: 100%;
  height: 100%;
  margin: 0;
  padding: 0;
  border: 0;
  background: transparent;
  pointer-events: none;
}
.hodler-credentials .cf-input {
  position: absolute;
  box-sizing: border-box;
  margin: 0;
  padding: 0;
  border: 0;
  outline: none;
  background: transparent;
  pointer-events: auto;
  appearance: none;
  -webkit-appearance: none;
}
.hodler-credentials .cf-input::placeholder {
  color: transparent;
}
.hodler-credentials .cf-input:-webkit-autofill,
.hodler-credentials .cf-input:-webkit-autofill:hover,
.hodler-credentials .cf-input:-webkit-autofill:focus {
  -webkit-box-shadow: 0 0 0 1000px var(--cf-fill, transparent) inset;
  -webkit-text-fill-color: var(--cf-text, inherit);
  caret-color: var(--cf-text, auto);
  transition: background-color 5000s ease-in-out 0s;
}
.hodler-credentials .cf-submit {
  position: absolute;
  left: -9999px;
  width: 1px;
  height: 1px;
  padding: 0;
  border: 0;
  opacity: 0;
  overflow: hidden;
}
''';

void ensureOverlayStylesInjected() {
  if (_stylesInjected) return;
  _stylesInjected = true;
  html.document.head!.append(html.StyleElement()..text = _overlayCss);
}

String cssColor(Color color) {
  final r = (color.r * 255).round();
  final g = (color.g * 255).round();
  final b = (color.b * 255).round();
  return 'rgba($r,$g,$b,${color.a.toStringAsFixed(3)})';
}

String cssFontFamily(TextStyle style) {
  final family = style.fontFamily;
  return family == null || family.isEmpty
      ? 'sans-serif'
      : '"$family", sans-serif';
}
