import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthFailure extends AuthState {
  final String message;

  const AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class AuthProfileLoaded extends AuthAuthenticated {
  final Map<String, dynamic> profile;

  const AuthProfileLoaded(super.user, this.profile);

  @override
  List<Object?> get props => [user, profile];
}

class AuthProfileError extends AuthAuthenticated {
  final String message;

  const AuthProfileError(super.user, this.message);

  @override
  List<Object?> get props => [user, message];
}
