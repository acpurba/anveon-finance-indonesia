// lib/features/auth/presentation/bloc/auth_state.dart

import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Aplikasi sedang cek user status (loading initial state)
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// User belum login / berhasil logout
class AuthUnauthenticated extends AuthState {
  final String? message;
  
  const AuthUnauthenticated({this.message});

  @override
  List<Object?> get props => [message];
}

/// User sedang proses login
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User berhasil login
class AuthAuthenticated extends AuthState {
  final UserEntity user;

  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// Error saat login
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Token sedang di-refresh
class AuthTokenRefreshing extends AuthState {
  const AuthTokenRefreshing();
}

/// Token gagal di-refresh (perlu login ulang)
class AuthTokenExpired extends AuthState {
  final String message;
  
  const AuthTokenExpired({
    this.message = 'Session Anda telah berakhir. Silakan login kembali.',
  });

  @override
  List<Object?> get props => [message];
}
