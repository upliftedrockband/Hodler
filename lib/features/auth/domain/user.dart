import 'dart:convert';
import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class UserModel extends Equatable {
  final String email;
  final bool isAuthenticated;
  final String? displayName;
  final String? avatarBase64;
  final String? avatarContentType;

  const UserModel({
    required this.email,
    required this.isAuthenticated,
    this.displayName,
    this.avatarBase64,
    this.avatarContentType,
  });

  Uint8List? get avatarBytes => avatarBase64 != null
      ? base64Decode(avatarBase64!)
      : null;

  @override
  List<Object?> get props => [email, isAuthenticated, displayName, avatarBase64, avatarContentType];
}
