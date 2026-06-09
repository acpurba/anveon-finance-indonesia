// lib/core/models/user_role.dart

enum UserRole {
  owner,
  manager,
  cashier,
  surveyor,
  deskCollector,
  fieldCollector,
  marketing,
  customer;

  /// Convert string dari API ke enum
  static UserRole? fromString(String? role) {
    if (role == null) return null;
    try {
      return UserRole.values.firstWhere(
        (e) => e.name.toLowerCase() == role.toLowerCase(),
        orElse: () => UserRole.customer, // default
      );
    } catch (e) {
      return UserRole.customer;
    }
  }

  String toStringValue() => name;

  bool get isManagement => this == UserRole.owner || this == UserRole.manager;
  
  bool get isCollector => 
      this == UserRole.surveyor ||
      this == UserRole.deskCollector ||
      this == UserRole.fieldCollector;

  String get displayName {
    switch (this) {
      case UserRole.owner:
        return 'Pemilik';
      case UserRole.manager:
        return 'Manajer';
      case UserRole.cashier:
        return 'Kasir';
      case UserRole.surveyor:
        return 'Surveyor';
      case UserRole.deskCollector:
        return 'Desk Collector';
      case UserRole.fieldCollector:
        return 'Field Collector';
      case UserRole.marketing:
        return 'Marketing';
      case UserRole.customer:
        return 'Nasabah';
    }
  }
}
