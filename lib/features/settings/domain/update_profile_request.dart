import 'package:equatable/equatable.dart';

class UpdateProfileRequestContract extends Equatable {
  final String? displayName;

  const UpdateProfileRequestContract({this.displayName});

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
      };

  @override
  List<Object?> get props => [displayName];
}
