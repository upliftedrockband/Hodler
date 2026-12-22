import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/admin/domain/admin_user.dart';

class InstanceSettingsState extends Equatable {
  /// Null until the settings were read.
  final InstanceSettings? settings;
  final bool loading;
  final bool saving;

  /// The last load or save failure: an [AdminErrorKeys] value or the server's
  /// message.
  final String? error;

  const InstanceSettingsState({
    this.settings,
    this.loading = true,
    this.saving = false,
    this.error,
  });

  @override
  List<Object?> get props => [settings, loading, saving, error];
}

/// The instance switches in the administration settings section.
class InstanceSettingsCubit extends Cubit<InstanceSettingsState> {
  InstanceSettingsCubit(this._service) : super(const InstanceSettingsState());

  final AdminService _service;

  Future<void> load() async {
    emit(InstanceSettingsState(settings: state.settings));
    final result = await _service.getSettings();
    if (isClosed) return;
    result.fold(
      (settings) =>
          emit(InstanceSettingsState(settings: settings, loading: false)),
      (error) => emit(
        InstanceSettingsState(
          settings: state.settings,
          loading: false,
          error: error,
        ),
      ),
    );
  }

  /// Saves the market feeds switch. Returns the error on failure, after
  /// restoring the previous value; the server's answer is the new state.
  Future<String?> setMarketFeedsEnabled(bool enabled) async {
    final previous = state.settings;
    emit(
      InstanceSettingsState(
        settings: InstanceSettings(marketFeedsEnabled: enabled),
        loading: false,
        saving: true,
      ),
    );
    final result = await _service.updateSettings(
      InstanceSettings(marketFeedsEnabled: enabled),
    );
    if (isClosed) return null;
    return result.fold(
      (settings) {
        emit(InstanceSettingsState(settings: settings, loading: false));
        return null;
      },
      (error) {
        emit(
          InstanceSettingsState(
            settings: previous,
            loading: false,
            error: error,
          ),
        );
        return error;
      },
    );
  }
}
