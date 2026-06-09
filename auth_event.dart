// lib/features/auth/presentation/bloc/auth_event.dart

import '../../domain/entities/user_entity.dart';

abstract class AuthEvent {
  const AuthEvent();
}

class AuthInitialize extends AuthEvent {
  /// Cek apakah user sudah login (saat app start)
  const AuthInitialize();
}

class AuthLoginRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthLoginRequested({
    required this.email,
    required this.password,
  });
}

class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

class AuthTokenRefreshed extends AuthEvent {
  const AuthTokenRefreshed();
}

class AuthUserUpdated extends AuthEvent {
  final UserEntity user;
  
  const AuthUserUpdated(this.user);
}
