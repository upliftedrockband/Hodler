// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
//
// import '../../../core/widgets/app_wrapper.dart';
// import '../application/auth_bloc.dart';
// import '../application/auth_events.dart';
// import '../application/auth_state.dart';
//
// class LoginPage extends StatelessWidget {
//   final TextEditingController emailController = TextEditingController();
//   final TextEditingController passwordController = TextEditingController();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: BlocListener<AuthBloc, AuthState>(
//         listener: (context, state) {
//           if (state is AuthAuthenticated) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => AppWrapper()),
//             );
//           } else if (state is AuthError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(state.message)),
//             );
//           }
//         },
//         child: _LoginForm(
//           emailController: emailController,
//           passwordController: passwordController,
//         ),
//       ),
//     );
//   }
// }
//
// class _LoginForm extends StatelessWidget {
//   final TextEditingController emailController;
//   final TextEditingController passwordController;
//
//   const _LoginForm({
//     required this.emailController,
//     required this.passwordController,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           TextFormField(
//             controller: emailController,
//             decoration: InputDecoration(labelText: 'Email'),
//           ),
//           TextFormField(
//             controller: passwordController,
//             obscureText: true,
//             decoration: InputDecoration(labelText: 'Password'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               context.read<AuthBloc>().add(
//                     LoginEvent(
//                       email: emailController.text,
//                       password: passwordController.text,
//                     ),
//                   );
//             },
//             child: Text('Login'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               context.read<AuthBloc>().add(
//                     RegisterEvent(
//                       email: emailController.text,
//                       password: passwordController.text,
//                     ),
//                   );
//             },
//             child: Text('Register'),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/input_decoration.dart';
import '../application/auth_bloc.dart';
import '../application/auth_events.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  static var emailController = TextEditingController();
  static var passwordController = TextEditingController();
  static const separatorBox = SizedBox(height: 20);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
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
    );
  }

  // Background Widget
  Widget _buildBackground(BuildContext context, Size size) {
    var backgroundCircle = Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(50),
      ),
    );

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.secondary,
            Theme.of(context).colorScheme.secondary.withOpacity(0.85),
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
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(50),
              ),
            ),
          ),
          Positioned(bottom: 120, right: 20, child: backgroundCircle),
        ],
      ),
    );
  }

  // Person Icon Widget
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

  // Login Form Widget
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
                  color: Colors.black.withOpacity(0.2),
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

// Extracted Login Form Widget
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
  late bool _isButtonDisabled;

  @override
  void initState() {
    super.initState();
    _isButtonDisabled = _loginFormKey.currentState?.validate() ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Login',
          style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
        ),
        LoginPage.separatorBox,
        Form(
          key: _loginFormKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () {
            setState(() {
              _isButtonDisabled = !_loginFormKey.currentState!.validate();
            });
          },
          child: Column(
            children: [
              TextFormField(
                controller: widget.emailController,
                autocorrect: false,
                keyboardType: TextInputType.emailAddress,
                decoration: FormFieldInputDecoration.buildInputDecoration(
                  labelText: 'Email',
                  hintText: 'example@mail.com',
                  prefixIcon: const Icon(Icons.alternate_email),
                ),
                validator: validateEmail,
              ),
              LoginPage.separatorBox,
              TextFormField(
                controller: widget.passwordController,
                obscureText: true,
                autocorrect: false,
                decoration: FormFieldInputDecoration.buildInputDecoration(
                  labelText: 'Password',
                  hintText: '********',
                  prefixIcon: const Icon(Icons.lock),
                ),
                validator: validatePassword,
              ),
              LoginPage.separatorBox,
            ],
          ),
        ),
        SizedBox(
          child: Column(
            children: [
              MaterialButton(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onPressed: _loginFormKey.currentState?.validate() ?? false
                    ? () => login(context)
                    : null,
                child: const Text('Login'),
              ),
              MaterialButton(
                padding: const EdgeInsets.symmetric(horizontal: 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                onPressed: _loginFormKey.currentState?.validate() ?? false
                    ? () => register(context)
                    : null,
                child: const Text('Create New Account'),
              ),
            ],
          ),
        ),
        LoginPage.separatorBox,
      ],
    );
  }

  String? validatePassword(value) {
    if (value == null || value.isEmpty || value.length < 6) {
      return 'Password must be at least 6 characters long';
    }
    return null;
  }

  String? validateEmail(String? value) {
    if (value == null || value.isEmpty || !value.contains('@')) {
      return 'Please enter a valid email';
    }
    return null;
  }

  void login(BuildContext context) {
    if (_loginFormKey.currentState!.validate()) {
      final email = widget.emailController.text;
      final password = widget.passwordController.text;

      context.read<AuthBloc>().add(
            LoginEvent(email: email, password: password),
          );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ups, am afraid this is not enough..'),
        ),
      );
    }
  }

  void register(BuildContext context) {
    if (_loginFormKey.currentState!.validate()) {
      final email = widget.emailController.text;
      final password = widget.passwordController.text;

      // Dispatch RegisterEvent to AuthBloc
      context.read<AuthBloc>().add(
            RegisterEvent(email: email, password: password),
          );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ups, am afraid this is not enough..'),
        ),
      );
    }
  }
}
