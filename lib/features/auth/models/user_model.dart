import 'package:flutter/foundation.dart';

/// The signed-in user. Deliberately minimal - the fields every app
/// shows (identity, name, email). Extend it with role, avatar URL, etc.
/// as your backend provides them.
@immutable
class UserModel {
  /// Creates a [UserModel].
  const UserModel({
    required this.id,
    required this.name,
    required this.email,
  });

  /// Parses the `user` object returned by the backend (see
  /// `docs/API_CONTRACT.md`). Accepts a numeric `id`.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: '${json['id']}',
      name: (json['name'] as String?) ?? '',
      email: json['email'] as String,
    );
  }

  /// Stable unique identifier.
  final String id;

  /// Display name.
  final String name;

  /// Email address.
  final String email;

  /// JSON form used for the locally cached copy.
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'email': email};

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserModel &&
          id == other.id &&
          name == other.name &&
          email == other.email);

  @override
  int get hashCode => Object.hash(id, name, email);
}
