// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

int _viewCounter = 0;
bool _stylesInjected = false;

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

enum _CredentialField { email, password }

void _ensureStylesInjected() {
  if (_stylesInjected) return;
  _stylesInjected = true;
  html.document.head!.append(html.StyleElement()..text = _overlayCss);
}

String _cssColor(Color color) {
  final r = (color.r * 255).round();
  final g = (color.g * 255).round();
  final b = (color.b * 255).round();
  return 'rgba($r,$g,$b,${color.a.toStringAsFixed(3)})';
}

String _cssFontFamily(TextStyle style) {
  final family = style.fontFamily;
  return family == null || family.isEmpty
      ? 'sans-serif'
      : '"$family", sans-serif';
}

/// Email + password fields for the login / registration form, on web.
///
/// Flutter web only gives the focused field's backing DOM input real
/// dimensions. Every other field in the same [AutofillGroup] collapses to a
/// 0x0 hidden input, so password managers such as Bitwarden (and the browser's
/// own autofill) refuse to fill the login form. This is a long-standing engine
/// limitation:
/// https://github.com/flutter/flutter/issues/127694
/// https://github.com/flutter/flutter/issues/174773
///
/// The fields are drawn with regular Flutter widgets. A real HTML `<form>`
/// containing two transparent, correctly sized `<input>` elements sits above
/// the fields only so browsers and password managers always see a complete
/// login form and can fill both fields at once.
class CredentialFields extends StatefulWidget {
  const CredentialFields({
    super.key,
    required this.emailController,
    required this.passwordController,
    required this.emailLabel,
    required this.passwordLabel,
    required this.emailHint,
    required this.passwordHint,
    required this.emailValidator,
    required this.passwordValidator,
    this.onSubmitted,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String emailLabel;
  final String passwordLabel;
  final String emailHint;
  final String passwordHint;
  final String? Function(String? value) emailValidator;
  final String? Function(String? value) passwordValidator;
  final VoidCallback? onSubmitted;

  @override
  State<CredentialFields> createState() => _CredentialFieldsState();
}

class _CredentialFieldsState extends State<CredentialFields> {
  static const double _fieldContentHeight = 20;

  late final String _instanceId =
      'hodler-credentials-${_viewCounter++}-${DateTime.now().microsecondsSinceEpoch}';
  late final String _viewType = _instanceId;

  final _stackKey = GlobalKey();
  final _emailContentKey = GlobalKey();
  final _passwordContentKey = GlobalKey();

  html.FormElement? _form;
  html.InputElement? _emailInput;
  html.InputElement? _passwordInput;

  _CredentialField? _focusedField;
  bool _emailTouched = false;
  bool _passwordTouched = false;

  @override
  void initState() {
    super.initState();
    _ensureStylesInjected();
    ui_web.platformViewRegistry.registerViewFactory(_viewType, (int viewId) {
      return _createForm();
    });
    widget.emailController.addListener(_onEmailControllerChanged);
    widget.passwordController.addListener(_onPasswordControllerChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyTheme();
    _applyLocalizedContent();
    _scheduleLayoutSync();
  }

  @override
  void didUpdateWidget(covariant CredentialFields oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.emailController != widget.emailController) {
      oldWidget.emailController.removeListener(_onEmailControllerChanged);
      widget.emailController.addListener(_onEmailControllerChanged);
      _emailInput?.value = widget.emailController.text;
    }
    if (oldWidget.passwordController != widget.passwordController) {
      oldWidget.passwordController.removeListener(_onPasswordControllerChanged);
      widget.passwordController.addListener(_onPasswordControllerChanged);
      _passwordInput?.value = widget.passwordController.text;
    }
    _applyTheme();
    _applyLocalizedContent();
    _scheduleLayoutSync();
  }

  @override
  void dispose() {
    widget.emailController.removeListener(_onEmailControllerChanged);
    widget.passwordController.removeListener(_onPasswordControllerChanged);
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
      _submitIfValid();
    });

    final emailInput = _createInput(
      type: 'email',
      name: 'username',
      autocomplete: 'username',
    )
      ..autofocus = true
      ..required = true
      ..value = widget.emailController.text;
    emailInput.setAttribute('inputmode', 'email');

    final passwordInput = _createInput(
      type: 'password',
      name: 'password',
      autocomplete: 'current-password',
    )
      ..required = true
      ..value = widget.passwordController.text;

    _bindInput(emailInput, _CredentialField.email, widget.emailController);
    _bindInput(
      passwordInput,
      _CredentialField.password,
      widget.passwordController,
    );

    final submitButton = html.ButtonElement()
      ..type = 'submit'
      ..className = 'cf-submit'
      ..tabIndex = -1
      ..text = widget.emailLabel;

    form.append(emailInput);
    form.append(passwordInput);
    form.append(submitButton);

    _form = form;
    _emailInput = emailInput;
    _passwordInput = passwordInput;

    _applyTheme();
    _applyLocalizedContent();
    _applyErrorState();
    _scheduleLayoutSync();
    return form;
  }

  html.InputElement _createInput({
    required String type,
    required String name,
    required String autocomplete,
  }) {
    final input = html.InputElement(type: type)
      ..id = '$_instanceId-$name'
      ..name = name
      ..className = 'cf-input';

    input.setAttribute('autocomplete', autocomplete);
    input.setAttribute('autocapitalize', 'none');
    input.setAttribute('autocorrect', 'off');
    input.setAttribute('spellcheck', 'false');
    input.setAttribute('aria-invalid', 'false');
    return input;
  }

  void _bindInput(
    html.InputElement input,
    _CredentialField field,
    TextEditingController controller,
  ) {
    input.onInput.listen((_) => _onNativeInput(input, field, controller));
    input.onChange.listen((_) => _onNativeInput(input, field, controller));
    input.onFocus.listen((_) {
      _syncControllerFromInput(input, controller);
      if (!mounted) return;
      setState(() => _focusedField = field);
    });
    input.onBlur.listen((_) {
      if (!mounted) return;
      setState(() {
        if (_focusedField == field) _focusedField = null;
        _markTouched(field);
      });
      _applyErrorState();
    });
    input.onKeyDown.listen((event) {
      if (event.key != 'Enter') return;
      event.preventDefault();
      if (field == _CredentialField.email) {
        _passwordInput?.focus();
      } else {
        _submitIfValid();
      }
    });
  }

  void _onNativeInput(
    html.InputElement input,
    _CredentialField field,
    TextEditingController controller,
  ) {
    _markTouched(field);
    _syncControllerFromInput(input, controller);
    if (!mounted) return;
    setState(() {});
    _applyErrorState();
  }

  void _syncControllerFromInput(
    html.InputElement input,
    TextEditingController controller,
  ) {
    final value = input.value ?? '';
    if (controller.text != value) {
      controller.text = value;
    }
  }

  void _onEmailControllerChanged() {
    final input = _emailInput;
    if (input == null) return;
    final value = widget.emailController.text;
    if ((input.value ?? '') != value) {
      input.value = value;
    }
    if (mounted) setState(() {});
    _applyErrorState();
  }

  void _onPasswordControllerChanged() {
    final input = _passwordInput;
    if (input == null) return;
    final value = widget.passwordController.text;
    if ((input.value ?? '') != value) {
      input.value = value;
    }
    if (mounted) setState(() {});
    _applyErrorState();
  }

  void _markTouched(_CredentialField field) {
    if (field == _CredentialField.email) {
      _emailTouched = true;
    } else {
      _passwordTouched = true;
    }
  }

  String? get _emailError =>
      _emailTouched ? widget.emailValidator(widget.emailController.text) : null;

  String? get _passwordError => _passwordTouched
      ? widget.passwordValidator(widget.passwordController.text)
      : null;

  void _applyErrorState() {
    final emailError = _emailError;
    final passwordError = _passwordError;
    _emailInput?.setAttribute(
      'aria-invalid',
      emailError == null ? 'false' : 'true',
    );
    _passwordInput?.setAttribute(
      'aria-invalid',
      passwordError == null ? 'false' : 'true',
    );
  }

  void _submitIfValid() {
    if (!mounted) return;
    setState(() {
      _emailTouched = true;
      _passwordTouched = true;
    });
    _applyErrorState();

    if (_emailError == null && _passwordError == null) {
      widget.onSubmitted?.call();
    }
  }

  void _applyLocalizedContent() {
    _emailInput?.setAttribute('aria-label', widget.emailLabel);
    _passwordInput?.setAttribute('aria-label', widget.passwordLabel);
    _applyErrorState();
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
      ..setProperty('--cf-fill', _cssColor(fill))
      ..setProperty('--cf-text', _cssColor(textColor));
    form.setAttribute('dir', isRtl ? 'rtl' : 'ltr');

    for (final input in [_emailInput, _passwordInput]) {
      if (input == null) continue;
      input.style
        ..fontSize = '${textStyle.fontSize ?? 16}px'
        ..fontFamily = _cssFontFamily(textStyle)
        ..fontWeight = '${(textStyle.fontWeight ?? FontWeight.w400).value}'
        ..letterSpacing = '${textStyle.letterSpacing ?? 0}px'
        ..color = _cssColor(textColor)
        ..textAlign = isRtl ? 'right' : 'left';
      input.style
        ..setProperty('caret-color', _cssColor(textColor))
        ..setProperty('-webkit-text-fill-color', _cssColor(textColor));
    }
  }

  void _scheduleLayoutSync() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _positionInputs();
    });
  }

  void _positionInputs() {
    final stackBox = _stackKey.currentContext?.findRenderObject() as RenderBox?;
    if (stackBox == null || !stackBox.hasSize) return;

    _positionInput(_emailInput, _emailContentKey, stackBox);
    _positionInput(_passwordInput, _passwordContentKey, stackBox);
  }

  void _positionInput(
    html.InputElement? input,
    GlobalKey contentKey,
    RenderBox stackBox,
  ) {
    if (input == null) return;
    final contentBox =
        contentKey.currentContext?.findRenderObject() as RenderBox?;
    if (contentBox == null || !contentBox.hasSize) return;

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

  Widget _buildField({
    required GlobalKey contentKey,
    required _CredentialField field,
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? errorText,
  }) {
    return InputDecorator(
      isEmpty: controller.text.isEmpty,
      isFocused: _focusedField == field,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        errorText: errorText,
      ),
      child: SizedBox(
        key: contentKey,
        width: double.infinity,
        height: _fieldContentHeight,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    _scheduleLayoutSync();

    return SizedBox(
      width: double.infinity,
      child: Stack(
        key: _stackKey,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildField(
                contentKey: _emailContentKey,
                field: _CredentialField.email,
                controller: widget.emailController,
                label: widget.emailLabel,
                hint: widget.emailHint,
                icon: Icons.alternate_email,
                errorText: _emailError,
              ),
              const SizedBox(height: 16),
              _buildField(
                contentKey: _passwordContentKey,
                field: _CredentialField.password,
                controller: widget.passwordController,
                label: widget.passwordLabel,
                hint: widget.passwordHint,
                icon: Icons.lock,
                errorText: _passwordError,
              ),
            ],
          ),
          Positioned.fill(
            child: HtmlElementView(viewType: _viewType),
          ),
        ],
      ),
    );
  }
}
