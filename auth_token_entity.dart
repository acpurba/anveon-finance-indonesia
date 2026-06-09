// lib/features/auth/domain/entities/auth_token_entity.dart

class AuthTokenEntity {
  final String accessToken;
  final String refreshToken;
  final DateTime expiresAt;

  const AuthTokenEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  bool get isExpiringSoon {
    final expiringThreshold = expiresAt.subtract(Duration(minutes: 5));
    return DateTime.now().isAfter(expiringThreshold);
  }
}
