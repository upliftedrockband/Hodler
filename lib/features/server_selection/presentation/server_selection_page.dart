import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/input_decoration.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/features/server_selection/application/server_state.dart';
import 'package:hodler/l10n/app_localizations.dart';

class ServerSelectionPage extends StatelessWidget {
  final bool allowBack;

  const ServerSelectionPage({super.key, this.allowBack = false});

  @override
  Widget build(BuildContext context) {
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
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1A1A1A),
                const Color(0xFF0D0D0D),
                Theme.of(context).scaffoldBackgroundColor,
              ],
            ),
          ),
          child: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 60),
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color:
                                    AppThemes.primary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: const Icon(
                                Icons.currency_bitcoin,
                                color: AppThemes.primary,
                                size: 44,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Hodler',
                              style: context.theme.textTheme.displayMedium
                                  ?.copyWith(
                                      fontSize: 32, letterSpacing: -1),
                            ),
                            const SizedBox(height: 48),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: BackdropFilter(
                                filter:
                                    ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: context.glassCard,
                                  child: const _ServerForm(),
                                ),
                              ),
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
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

  static const _separatorBox = Gaps.gap16;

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
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.selectServer,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          _separatorBox,
          Text(
            l10n.selectServerSubtitle,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
            ),
            textAlign: TextAlign.center,
          ),
          _separatorBox,
          TextFormField(
            controller: _controller,
            autocorrect: false,
            keyboardType: TextInputType.url,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: FormFieldInputDecoration.buildInputDecoration(
              labelText: l10n.serverAddress,
              hintText: l10n.serverAddressHint,
              prefixIcon: const Icon(Icons.link),
            ),
            validator: _validateUri,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.serverUrlHint,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.7),
                ),
          ),
          _separatorBox,
          BlocBuilder<ServerBloc, ServerState>(
            builder: (context, state) {
              final isLoading = state is ServerLoading;
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 50, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: isLoading ? null : () => _save(context),
                  child: isLoading
                      ? const LoadingIndicator()
                      : Text(l10n.connect),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _save(BuildContext context) {
    if (_formKey.currentState!.validate()) {
      context
          .read<ServerBloc>()
          .add(SaveServerUri(_controller.text.trim()));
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
