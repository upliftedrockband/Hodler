import 'package:equatable/equatable.dart';
import 'package:hodler/features/auth/domain/user.dart';

class ProfileResponse extends Equatable {
  final String userId;
  final String email;
  final String? displayName;
  final String? avatarUrl;

  const ProfileResponse({
    required this.userId,
    required this.email,
    this.displayName,
    this.avatarUrl,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      userId: json['userId'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
    );
  }

  UserModel toUserModel() => UserModel(
        email: email,
        isAuthenticated: true,
        displayName: displayName,
        avatarUrl: avatarUrl,
      );

  @override
  List<Object?> get props => [userId, email, displayName, avatarUrl];
}
