// lib/features/auth/data/repositories/auth_repository_impl.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/login_response_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource localDataSource;
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
  });

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Call remote API
      final response = await remoteDataSource.login(
        email: email,
        password: password,
      );

      // Simpan token dan user data di local storage
      await localDataSource.saveToken(response.token);
      await localDataSource.saveUser(response.user);

      return Right(response.user);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await remoteDataSource.logout();
      await localDataSource.deleteToken();
      await localDataSource.deleteUser();

      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getCurrentUser() async {
    try {
      // Cek local storage terlebih dahulu
      final localUser = await localDataSource.getUser();
      if (localUser != null) {
        return Right(localUser);
      }

      return Left(CacheFailure('User tidak ditemukan'));
    } catch (e) {
      return Left(CacheFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> refreshToken(String refreshToken) async {
    try {
      final newToken = await remoteDataSource.refreshToken(refreshToken);
      await localDataSource.saveToken(newToken);

      return Right(newToken.accessToken);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
