import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/input_decoration.dart';
import '../application/auth_bloc.dart';
import '../application/auth_event.dart';
import '../application/auth_state.dart';

class LoginPage extends StatelessWidget {
  final notificationService = getIt<NotificationService>();

  LoginPage({super.key});

  static var emailController = TextEditingController();
  static var passwordController = TextEditingController();
  static const separatorBox = SizedBox(height: 20);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          notificationService.error(context, state.message);
        }
        if (state is AuthUserCreated) {
          notificationService.success(context, AuthUserCreated.message);
        }
        if (state is AuthLoading) {
          notificationService.showSnackBar(
              context, AppLocalizations.of(context)!.loading);
        }
      },
      child: Scaffold(
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            children: [
              _buildBackground(context, size),
              _buildPersonIcon(size),
              _buildLoginForm(size, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground(BuildContext context, Size size) {
    var backgroundCircle = Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(5),
        borderRadius: BorderRadius.circular(50),
      ),
    );
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.secondary,
            Theme.of(context).colorScheme.secondary.withAlpha(85),
          ],
        ),
      ),
      width: double.infinity,
      height: size.height * 0.4,
      child: Stack(
        children: [
          Positioned(top: 50, left: 50, child: backgroundCircle),
          Positioned(top: -40, left: -30, child: backgroundCircle),
          Positioned(top: -50, right: -20, child: backgroundCircle),
          Positioned(
            bottom: 30,
            left: 10,
            child: backgroundCircle = Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(10),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Positioned(bottom: 120, right: 20, child: backgroundCircle),
        ],
      ),
    );
  }

  Widget _buildPersonIcon(Size size) {
    return SafeArea(
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: size.height * 0.05),
        child: const Icon(
          Icons.person_pin,
          color: Colors.white,
          size: 100,
        ),
      ),
    );
  }

  Widget _buildLoginForm(Size size, BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(height: size.height * 0.3),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 10,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: _LoginForm(
              emailController: emailController,
              passwordController: passwordController,
            ),
          ),
          LoginPage.separatorBox,
          LoginPage.separatorBox,
        ],
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;

  const _LoginForm({
    required this.emailController,
    required this.passwordController,
  });

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _loginFormKey = GlobalKey<FormState>();
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    widget.emailController.addListener(_onFieldChanged);
    widget.passwordController.addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    widget.emailController.removeListener(_onFieldChanged);
    widget.passwordController.removeListener(_onFieldChanged);
    super.dispose();
  }

  void _onFieldChanged() {
    final valid = validateEmail(widget.emailController.text) == null &&
        validatePassword(widget.passwordController.text) == null;
    if (valid != _isFormValid) {
      setState(() => _isFormValid = valid);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      children: [
        Text(
          l10n.login,
          style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),
        LoginPage.separatorBox,
        AutofillGroup(
          child: Form(
            key: _loginFormKey,
            child: Column(
              children: [
                TextFormField(
                  controller: widget.emailController,
                  autocorrect: false,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: FormFieldInputDecoration.buildInputDecoration(
                    labelText: l10n.email,
                    hintText: l10n.emailHint,
                    prefixIcon: const Icon(Icons.alternate_email),
                  ),
                  validator: validateEmail,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                ),
                LoginPage.separatorBox,
                TextFormField(
                  controller: widget.passwordController,
                  obscureText: true,
                  autocorrect: false,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  decoration: FormFieldInputDecoration.buildInputDecoration(
                    labelText: l10n.password,
                    hintText: l10n.passwordHint,
                    prefixIcon: const Icon(Icons.lock),
                  ),
                  validator: validatePassword,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                ),
                LoginPage.separatorBox,
              ],
            ),
          ),
        ),
        SizedBox(
          child: Column(
            children: [
              MaterialButton(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                color: Theme.of(context).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onPressed: _isFormValid ? () => login(context) : null,
                child: Text(l10n.login),
              ),
              Gaps.gap12,
              MaterialButton(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onPressed: _isFormValid ? () => register(context) : null,
                child: Text(l10n.createNewAccount),
              ),
            ],
          ),
        ),
        LoginPage.separatorBox,
        TextButton.icon(
          onPressed: () => _changeServer(context),
          icon: const Icon(Icons.dns_outlined, size: 16),
          label: Text(
            l10n.changeServer,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        LoginPage.separatorBox,
      ],
    );
  }

  String? validatePassword(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty || value.length < 6) {
      return l10n.passwordValidation;
    }
    return null;
  }

  String? validateEmail(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if (value == null || value.isEmpty || !value.contains('@')) {
      return l10n.emailValidation;
    }
    return null;
  }

  void login(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loginFormKey.currentState!.validate()) {
      final email = widget.emailController.text;
      final password = widget.passwordController.text;
      context.read<AuthBloc>().add(
            LoginEvent(email: email, password: password),
          );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.validationErrorInvalid),
        ),
      );
    }
  }

  void register(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loginFormKey.currentState!.validate()) {
      final email = widget.emailController.text;
      final password = widget.passwordController.text;
      context.read<AuthBloc>().add(
            RegisterEvent(email: email, password: password),
          );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.validationErrorInvalid),
        ),
      );
    }
  }

  void _changeServer(BuildContext context) {
    context.read<ServerBloc>().add(const ClearServerUri());
  }
}
