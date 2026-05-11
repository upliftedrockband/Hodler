import 'package:equatable/equatable.dart';
import 'package:hodler/features/auth/domain/user.dart';

class ProfileResponse extends Equatable {
  final String userId;
  final String email;
  final String displayName;
  final String? avatarBase64;
  final String? avatarContentType;

  const ProfileResponse({
    required this.userId,
    required this.email,
    required this.displayName,
    this.avatarBase64,
    this.avatarContentType,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      userId: json['userId'] as String,
      email: json['email'] as String,
      displayName: json['displayName'] as String? ?? json['email'] as String,
      avatarBase64: json['avatarBase64'] as String?,
      avatarContentType: json['avatarContentType'] as String?,
    );
  }

  UserModel toUserModel() => UserModel(
        email: email,
        isAuthenticated: true,
        displayName: displayName,
        avatarBase64: avatarBase64,
        avatarContentType: avatarContentType,
      );

  @override
  List<Object?> get props => [userId, email, displayName, avatarBase64, avatarContentType];
}
