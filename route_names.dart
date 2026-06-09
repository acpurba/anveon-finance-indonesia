// lib/config/router/route_names.dart

/// Semua nama route di aplikasi
class RouteNames {
  // Auth
  static const String splash = 'splash';
  static const String login = 'login';

  // Dashboard
  static const String dashboard = 'dashboard';
  static const String ownerManagerDashboard = 'owner-manager-dashboard';
  static const String cashierDashboard = 'cashier-dashboard';
  static const String surveyorCollectorDashboard = 'surveyor-collector-dashboard';
  static const String customerDashboard = 'customer-dashboard';

  // Transaction
  static const String incomingTransaction = 'incoming-transaction';
  static const String transactionHistory = 'transaction-history';

  // Verification
  static const String verificationTasks = 'verification-tasks';
  static const String verificationDetail = 'verification-detail';

  // Profile
  static const String profile = 'profile';
  static const String editProfile = 'edit-profile';

  // Branch (Manajer/Owner)
  static const String branches = 'branches';
  static const String branchDetail = 'branch-detail';

  // Loan Info (Nasabah)
  static const String loanInfo = 'loan-info';
  static const String paymentHistory = 'payment-history';

  // Error
  static const String unauthorizedError = 'unauthorized-error';
  static const String notFoundError = 'not-found-error';
}
