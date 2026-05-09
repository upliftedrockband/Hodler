import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/settings/domain/settings_error_mapper.dart';

import '../application/settings_bloc.dart';
import '../application/settings_event.dart';
import '../application/settings_state.dart';
import '../domain/add_api_key_request.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<SettingsBloc>()..add(LoadSettings(userId: '123')),
      child: Scaffold(
        appBar: AppBar(
          title: Text('Settings'),
        ),
        body: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            if (state is SettingsLoading) {
              return Center(child: CircularProgressIndicator());
            } else if (state is SettingsLoaded) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Email: ${state.user.email}'),
                    Text('Authenticated: ${state.user.isAuthenticated}'),
                    ElevatedButton(
                      onPressed: () {
                        context.read<SettingsBloc>().add(
                              AddApiKey(
                                request: AddApiKeyRequestContract(
                                  userId: '123',
                                  apiKeyValue: 'your_api_key',
                                  apiKeyName: 'My API Key',
                                  secret: 'your_secret',
                                ),
                              ),
                            );
                      },
                      child: Text('Add API Key'),
                    ),
                  ],
                ),
              );
            } else if (state is ApiKeyAdded) {
              return Center(child: Text('API Key Added Successfully!'));
            } else if (state is SettingsError) {
              return Center(
                  child: Text(localizedSettingsError(context, state.message)));
            } else {
              return Center(child: Text('Initial State'));
            }
          },
        ),
      ),
    );
  }
}
