import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:identity_demo/widgets/input_decoration.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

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
              buildBackground(context, size),
              buildPersonIcon(size),
              buildLoginForm(size, context),
            ],
          )),
    );
  }

  SingleChildScrollView buildLoginForm(Size size, BuildContext context) {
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
                  )
                ]),
            child: Column(
              children: [
                const Text(
                  'Login',
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
                ),
                separatorBox,
                Form(
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    children: [
                      TextFormField(
                        autocorrect: false,
                        keyboardType: TextInputType.emailAddress,
                        decoration:
                            FormFieldInputDecoration.buildInputDecoration(
                          labelText: 'Email',
                          hintText: 'example@mail.com',
                          prefixIcon: const Icon(Icons.alternate_email),
                        ),
                        validator: validateEmail,
                      ),
                      separatorBox,
                      TextFormField(
                        obscureText: true,
                        autocorrect: false,
                        decoration:
                            FormFieldInputDecoration.buildInputDecoration(
                          labelText: 'Password',
                          hintText: '********',
                          prefixIcon: const Icon(Icons.lock),
                        ),
                        validator: validatePassword,
                      ),
                      separatorBox,
                      MaterialButton(
                        padding: const EdgeInsets.symmetric(horizontal: 50),
                        color: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        textColor: Colors.white,
                        onPressed: () {
                          log('Login button pressed');
                          // log form values
                          Navigator.pushReplacementNamed(context, 'home');
                        },
                        child: const Text('Login'),
                      ),
                      separatorBox,
                    ],
                  ),
                ),
              ],
            ),
          ),
          separatorBox,
          separatorBox,
          Text(
            'Create new account',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.secondary),
          ),
        ],
      ),
    );
  }

  SafeArea buildPersonIcon(Size size) {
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

  Container buildBackground(BuildContext context, Size size) {
    var backgroundCircle = Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(50)),
    );

    return Container(
      decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
        Theme.of(context).colorScheme.secondary,
        Theme.of(context).colorScheme.secondary.withOpacity(0.85),
      ])),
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
                    borderRadius: BorderRadius.circular(50)),
              )),
          Positioned(bottom: 120, right: 20, child: backgroundCircle),
        ],
      ),
    );
  }

  String? validatePassword(value) {
    // TODO: implement password validation with regex
    if (value == null || value.isEmpty || value.length < 6) {
      return 'Password must be at least 6 characters long';
    }

    return null;
  }

  String? validateEmail(String? value) {
    // TODO: implement email validation with regex
    if (value == null || value.isEmpty || !value.contains('@')) {
      return 'Please enter a valid email';
    }

    return null;
  }
}
