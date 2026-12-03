import 'package:equatable/equatable.dart';

class ChangePasswordRequestContract extends Equatable {
  final String currentPassword;
  final String newPassword;

  const ChangePasswordRequestContract({
    required this.currentPassword,
    required this.newPassword,
  });

  Map<String, dynamic> toJson() => {
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      };

  @override
  List<Object?> get props => [currentPassword, newPassword];
}
