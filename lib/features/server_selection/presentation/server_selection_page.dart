import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/widgets/input_decoration.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ServerSelectionPage extends StatelessWidget {
  final bool allowBack;

  const ServerSelectionPage({super.key, this.allowBack = false});

  static const separatorBox = Gaps.gap16;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return BlocListener<ServerBloc, ServerState>(
      listener: (context, state) {
        if (state is ServerError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
        if (state is ServerConfigured && allowBack) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        body: SizedBox(
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            children: [
              _buildBackground(context, size),
              _buildServerIcon(size),
              _buildForm(size, context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground(BuildContext context, Size size) {
    final circle = Container(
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
          Positioned(top: 50, left: 50, child: circle),
          Positioned(top: -40, left: -30, child: circle),
          Positioned(top: -50, right: -20, child: circle),
          Positioned(bottom: 30, left: 10, child: circle),
          Positioned(bottom: 120, right: 20, child: circle),
        ],
      ),
    );
  }

  Widget _buildServerIcon(Size size) {
    return SafeArea(
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: size.height * 0.05),
        child: const Icon(
          Icons.dns_outlined,
          color: Colors.white,
          size: 100,
        ),
      ),
    );
  }

  Widget _buildForm(Size size, BuildContext context) {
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
            child: const _ServerForm(),
          ),
          separatorBox,
          separatorBox,
        ],
      ),
    );
  }
}

class _ServerForm extends StatefulWidget {
  const _ServerForm();

  @override
  State<_ServerForm> createState() => _ServerFormState();
}

class _ServerFormState extends State<_ServerForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final currentState = context.read<ServerBloc>().state;
    final current = currentState is ServerConfigured ? currentState.uri : '';
    _controller = TextEditingController(text: current);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.selectServer,
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        ServerSelectionPage.separatorBox,
        Text(
          l10n.selectServerSubtitle,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          ),
          textAlign: TextAlign.center,
        ),
        ServerSelectionPage.separatorBox,
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: TextFormField(
            controller: _controller,
            autocorrect: false,
            keyboardType: TextInputType.url,
            decoration: FormFieldInputDecoration.buildInputDecoration(
              labelText: l10n.serverAddress,
              hintText: l10n.serverAddressHint,
              prefixIcon: const Icon(Icons.link),
            ),
            validator: _validateUri,
          ),
        ),
        ServerSelectionPage.separatorBox,
        BlocBuilder<ServerBloc, ServerState>(
          builder: (context, state) {
            final isLoading = state is ServerLoading;
            return SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 50, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: isLoading ? null : () => _save(context),
                child:
                    isLoading ? const LoadingIndicator() : Text(l10n.connect),
              ),
            );
          },
        ),
      ],
    );
  }

  void _save(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context.read<ServerBloc>().add(SaveServerUri(_controller.text.trim()));
    }
  }

  String? _validateUri(String? value) {
    final l10n = AppLocalizations.of(context)!;
    return switch (ServerBloc.checkUri(value)) {
      ServerUriError.empty => l10n.serverUrlValidationRequired,
      ServerUriError.invalidFormat => l10n.serverUrlValidationInvalid,
      null => null,
    };
  }
}
