import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String email;
  final bool isAuthenticated;

  const UserModel({
    required this.email,
    required this.isAuthenticated,
  });

  @override
  List<Object?> get props => [email, isAuthenticated];
}
