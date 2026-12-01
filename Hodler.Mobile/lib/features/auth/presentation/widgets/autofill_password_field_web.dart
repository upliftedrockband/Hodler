// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

import 'autofill_overlay_styles.dart';

int _viewCounter = 0;

/// A single password field that password-manager extensions can fill, on web.
///
/// Flutter web only gives the focused field's backing DOM input real
/// dimensions. The field next to an autofocused OTP input therefore collapses
/// to a 0x0 hidden input, so password managers such as Bitwarden refuse to fill
/// it. This is the same engine limitation the login form works around:
/// https://github.com/flutter/flutter/issues/127694
/// https://github.com/flutter/flutter/issues/174773
///
/// The field is drawn with a regular [InputDecorator]. A real HTML `<form>`
/// holding one transparent, correctly sized password `<input>` sits above it,
/// so browsers and password managers always see a fillable password field.
class AutofillPasswordField extends StatefulWidget {
  const AutofillPasswordField({
    super.key,
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  @override
  State<AutofillPasswordField> createState() => _AutofillPasswordFieldState();
}

class _AutofillPasswordFieldState extends State<AutofillPasswordField> {
  static const double _fieldContentHeight = 20;

  late final String _instanceId =
      'hodler-password-${_viewCounter++}-${DateTime.now().microsecondsSinceEpoch}';
  late final String _viewType = _instanceId;

  final _stackKey = GlobalKey();
  final _contentKey = GlobalKey();

  html.FormElement? _form;
  html.InputElement? _input;

  ScrollPosition? _scrollPosition;
  bool _syncScheduled = false;
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    ensureOverlayStylesInjected();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return _createForm();
    });
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _scrollPosition) {
      _scrollPosition?.removeListener(_scheduleLayoutSync);
      _scrollPosition = position?..addListener(_scheduleLayoutSync);
    }
    _applyTheme();
    _applyLocalizedContent();
    _scheduleLayoutSync();
  }

  @override
  void didUpdateWidget(covariant AutofillPasswordField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
      _input?.value = widget.controller.text;
    }
    _applyTheme();
    _applyLocalizedContent();
    _scheduleLayoutSync();
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_scheduleLayoutSync);
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  html.FormElement _createForm() {
    final form = html.FormElement()
      ..className = 'hodler-credentials'
      ..setAttribute('autocomplete', 'on')
      ..setAttribute('novalidate', '')
      ..setAttribute('method', 'post')
      ..setAttribute('action', '#');

    form.onSubmit.listen((event) {
      event.preventDefault();
      widget.onSubmitted?.call();
    });

    final input = html.InputElement(type: 'password')
      ..id = '$_instanceId-password'
      ..name = 'password'
      ..className = 'cf-input'
      ..autofocus = widget.autofocus
      ..value = widget.controller.text;

    input.setAttribute('autocomplete', 'current-password');
    input.setAttribute('autocapitalize', 'none');
    input.setAttribute('autocorrect', 'off');
    input.setAttribute('spellcheck', 'false');
    input.setAttribute('aria-label', widget.label);

    input.onInput.listen((_) => _onNativeInput(input));
    input.onChange.listen((_) => _onNativeInput(input));
    input.onFocus.listen((_) {
      _syncControllerFromInput(input);
      if (!mounted) return;
      setState(() => _focused = true);
    });
    input.onBlur.listen((_) {
      if (mounted) setState(() => _focused = false);
    });
    input.onKeyDown.listen((event) {
      if (event.key != 'Enter') return;
      event.preventDefault();
      widget.onSubmitted?.call();
    });

    final submitButton = html.ButtonElement()
      ..type = 'submit'
      ..className = 'cf-submit'
      ..tabIndex = -1
      ..text = widget.label;

    form.append(input);
    form.append(submitButton);

    _form = form;
    _input = input;

    _applyTheme();
    _applyLocalizedContent();
    _scheduleLayoutSync();
    return form;
  }

  void _onNativeInput(html.InputElement input) {
    _syncControllerFromInput(input);
    widget.onChanged?.call(input.value ?? '');
    if (mounted) setState(() {});
  }

  void _syncControllerFromInput(html.InputElement input) {
    final value = input.value ?? '';
    if (widget.controller.text != value) {
      widget.controller.text = value;
    }
  }

  void _onControllerChanged() {
    final input = _input;
    if (input == null) return;
    final value = widget.controller.text;
    if ((input.value ?? '') != value) {
      input.value = value;
    }
    if (mounted) setState(() {});
  }

  void _applyLocalizedContent() {
    _input?.setAttribute('aria-label', widget.label);
  }

  void _applyTheme() {
    final form = _form;
    if (form == null || !mounted) return;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final inputTheme = theme.inputDecorationTheme;
    final textStyle = theme.textTheme.bodyLarge ?? const TextStyle();
    final textColor = textStyle.color ?? scheme.onSurface;
    final fill = inputTheme.fillColor ?? scheme.surfaceContainerHighest;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    form.style
      ..setProperty('--cf-fill', cssColor(fill))
      ..setProperty('--cf-text', cssColor(textColor));
    form.setAttribute('dir', isRtl ? 'rtl' : 'ltr');

    final input = _input;
    if (input == null) return;
    input.style
      ..fontSize = '${textStyle.fontSize ?? 16}px'
      ..fontFamily = cssFontFamily(textStyle)
      ..fontWeight = '${(textStyle.fontWeight ?? FontWeight.w400).value}'
      ..letterSpacing = '${textStyle.letterSpacing ?? 0}px'
      ..textAlign = isRtl ? 'right' : 'left';
    input.style
      ..setProperty('caret-color', cssColor(textColor))
      ..setProperty('-webkit-text-fill-color', cssColor(textColor));
  }

  void _scheduleLayoutSync() {
    if (_syncScheduled) return;
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) return;
      _positionInput();
    });
  }

  void _positionInput() {
    final input = _input;
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    final contentBox =
        _contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (input == null ||
        stackBox == null ||
        !stackBox.hasSize ||
        contentBox == null ||
        !contentBox.hasSize) {
      return;
    }

    final topLeft = stackBox.globalToLocal(
      contentBox.localToGlobal(Offset.zero),
    );
    final size = contentBox.size;

    input.style
      ..left = '${topLeft.dx}px'
      ..top = '${topLeft.dy}px'
      ..width = '${size.width}px'
      ..height = '${size.height}px'
      ..lineHeight = '${size.height}px';
  }

  @override
  Widget build(BuildContext context) {
    _scheduleLayoutSync();

    return SizedBox(
      width: double.infinity,
      child: Stack(
        key: _stackKey,
        children: [
          InputDecorator(
            isEmpty: widget.controller.text.isEmpty,
            isFocused: _focused,
            decoration: InputDecoration(labelText: widget.label),
            child: SizedBox(
              key: _contentKey,
              width: double.infinity,
              height: _fieldContentHeight,
            ),
          ),
          Positioned.fill(child: HtmlElementView(viewType: _viewType)),
        ],
      ),
    );
  }
}
