import 'package:equatable/equatable.dart';

/// Who is signed in, as Google knows them.
class AuthUser extends Equatable {
  const AuthUser({required this.id, this.displayName});

  final String id;
  final String? displayName;

  @override
  List<Object?> get props => [id, displayName];
}
