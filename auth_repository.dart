// lib/features/auth/domain/repositories/auth_repository.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  /// Login dengan email dan password
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  /// Logout user
  Future<Either<Failure, void>> logout();

  /// Ambil user yang sedang login
  Future<Either<Failure, UserEntity>> getCurrentUser();

  /// Refresh token dengan refresh token
  Future<Either<Failure, String>> refreshToken(String refreshToken);
}
