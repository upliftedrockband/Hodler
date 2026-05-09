import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String email;
  final bool isAuthenticated;
  final String? displayName;
  final String? avatarUrl;

  const UserModel({
    required this.email,
    required this.isAuthenticated,
    this.displayName,
    this.avatarUrl,
  });

  @override
  List<Object?> get props => [email, isAuthenticated, displayName, avatarUrl];
}
