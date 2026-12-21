import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/admin/domain/admin_user.dart';

enum AdminUsersStatus { loading, loaded, failure }

class AdminUsersState extends Equatable {
  final AdminUsersStatus status;
  final List<AdminUser> users;

  /// Why the list could not be loaded: an [AdminErrorKeys] value or the
  /// server's message.
  final String? error;

  /// True while a create, reset, role or delete request is in flight.
  final bool busy;

  const AdminUsersState({
    this.status = AdminUsersStatus.loading,
    this.users = const [],
    this.error,
    this.busy = false,
  });

  AdminUsersState copyWith({
    AdminUsersStatus? status,
    List<AdminUser>? users,
    String? error,
    bool clearError = false,
    bool? busy,
  }) => AdminUsersState(
    status: status ?? this.status,
    users: users ?? this.users,
    error: clearError ? null : error ?? this.error,
    busy: busy ?? this.busy,
  );

  @override
  List<Object?> get props => [status, users, error, busy];
}

/// The user list on the administration page.
///
/// Actions return the service result so the page can show a one-time
/// temporary password or the server's refusal; the list itself is re-read
/// from the API after every change rather than patched locally.
class AdminUsersCubit extends Cubit<AdminUsersState> {
  AdminUsersCubit(this._service) : super(const AdminUsersState());

  final AdminService _service;

  Future<void> load() async {
    if (state.users.isEmpty) {
      emit(state.copyWith(status: AdminUsersStatus.loading, clearError: true));
    }
    final result = await _service.listUsers();
    if (isClosed) return;
    result.fold(
      (users) => emit(
        state.copyWith(
          status: AdminUsersStatus.loaded,
          users: users,
          clearError: true,
        ),
      ),
      (error) =>
          emit(state.copyWith(status: AdminUsersStatus.failure, error: error)),
    );
  }

  Future<Either<CreatedAdminUser, String>> createUser({
    required String email,
    required bool isAdmin,
  }) => _run(() => _service.createUser(email: email, isAdmin: isAdmin));

  Future<Either<String, String>> resetPassword(String userId) =>
      _run(() => _service.resetPassword(userId));

  Future<Either<bool, String>> setAdmin(String userId, bool isAdmin) =>
      _run(() => _service.setAdmin(userId, isAdmin));

  Future<Either<bool, String>> deleteUser(String userId) =>
      _run(() => _service.deleteUser(userId));

  Future<Either<T, String>> _run<T>(
    Future<Either<T, String>> Function() action,
  ) async {
    emit(state.copyWith(busy: true));
    final result = await action();
    if (isClosed) return result;
    if (result.isLeft()) {
      await load();
    }
    if (!isClosed) emit(state.copyWith(busy: false));
    return result;
  }
}
