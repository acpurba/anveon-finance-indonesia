// lib/config/router/app_router.dart

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/models/user_role.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/dashboard/presentation/pages/owner_manager_dashboard.dart';
import '../../features/dashboard/presentation/pages/cashier_dashboard.dart';
import '../../features/dashboard/presentation/pages/surveyor_collector_dashboard.dart';
import '../../features/dashboard/presentation/pages/customer_dashboard.dart';
import '../../features/transaction/presentation/pages/incoming_transaction_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import 'route_names.dart';
import 'route_guards.dart';

class AppRouter {
  final AuthBloc authBloc;

  AppRouter(this.authBloc);

  /// Listener untuk auth state changes
  /// Merupakan bagian dari GoRouter redirect logic
  late final GoRouter router = GoRouter(
    navigatorKey: GlobalKey<NavigatorState>(),
    debugLogDiagnostics: true,
    initialLocation: '/${RouteNames.splash}',
    
    /// Redirect: Handle navigation berdasarkan auth state dan role
    redirect: (context, state) {
      final location = state.location;
      final authState = authBloc.state;

      // Jika masih loading, tetap di splash
      if (authState is AuthInitial || authState is AuthLoading) {
        if (location != '/${RouteNames.splash}') {
          return '/${RouteNames.splash}';
        }
      }

      // Jika sudah login (AuthAuthenticated)
      if (authState is AuthAuthenticated) {
        // Jika di login/splash, redirect ke dashboard sesuai role
        if (location == '/${RouteNames.login}' ||
            location == '/${RouteNames.splash}') {
          final dashboardRoute = RouteGuards.getRoleDashboardRoute(
            authState.user.role,
          );
          return dashboardRoute;
        }

        // Cek akses berdasarkan role
        // Owner/Manager hanya akses management routes
        if (authState.user.role.isManagement) {
          if (location.contains('cashier') ||
              location.contains('collector') ||
              location.contains('customer')) {
            return '/${RouteNames.unauthorizedError}';
          }
        }

        // Kasir hanya akses cashier routes
        if (authState.user.role == UserRole.cashier) {
          if (!location.contains('cashier') &&
              !location.contains('dashboard') &&
              !location.contains('profile')) {
            return '/${RouteNames.unauthorizedError}';
          }
        }

        // Collector hanya akses collector routes
        if (authState.user.role.isCollector) {
          if (!location.contains('surveyor') &&
              !location.contains('verification') &&
              !location.contains('dashboard') &&
              !location.contains('profile')) {
            return '/${RouteNames.unauthorizedError}';
          }
        }

        // Customer hanya akses customer routes
        if (authState.user.role == UserRole.customer) {
          if (!location.contains('customer') &&
              !location.contains('dashboard') &&
              !location.contains('profile') &&
              !location.contains('loan')) {
            return '/${RouteNames.unauthorizedError}';
          }
        }

        return null; // Allow navigation
      }

      // Jika belum login, redirect ke login (kecuali error pages)
      if (authState is AuthUnauthenticated ||
          authState is AuthError ||
          authState is AuthTokenExpired) {
        if (location != '/${RouteNames.login}' &&
            location != '/${RouteNames.splash}' &&
            !location.contains('error')) {
          return '/${RouteNames.login}';
        }
      }

      return null; // Allow navigation
    },

    /// Route configuration
    routes: [
      /// Auth Routes
      GoRoute(
        path: '/${RouteNames.splash}',
        name: RouteNames.splash,
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/${RouteNames.login}',
        name: RouteNames.login,
        builder: (context, state) => const LoginPage(),
      ),

      /// Dashboard Routes
      GoRoute(
        path: '/dashboard',
        name: RouteNames.dashboard,
        builder: (context, state) {
          final authState = context.read<AuthBloc>().state;
          if (authState is AuthAuthenticated) {
            return _buildDashboardByRole(authState.user.role);
          }
          return const SizedBox(); // Fallback
        },
        routes: [
          GoRoute(
            path: 'owner-manager',
            name: RouteNames.ownerManagerDashboard,
            builder: (context, state) => const OwnerManagerDashboard(),
          ),
          GoRoute(
            path: 'cashier',
            name: RouteNames.cashierDashboard,
            builder: (context, state) => const CashierDashboard(),
          ),
          GoRoute(
            path: 'surveyor-collector',
            name: RouteNames.surveyorCollectorDashboard,
            builder: (context, state) =>
                const SurveyorCollectorDashboard(),
          ),
          GoRoute(
            path: 'customer',
            name: RouteNames.customerDashboard,
            builder: (context, state) => const CustomerDashboard(),
          ),
        ],
      ),

      /// Transaction Routes
      GoRoute(
        path: '/transaction/incoming',
        name: RouteNames.incomingTransaction,
        builder: (context, state) => const IncomingTransactionPage(),
      ),

      /// Profile Route
      GoRoute(
        path: '/profile',
        name: RouteNames.profile,
        builder: (context, state) => const ProfilePage(),
      ),

      /// Error Routes
      GoRoute(
        path: '/${RouteNames.unauthorizedError}',
        name: RouteNames.unauthorizedError,
        builder: (context, state) => const UnauthorizedErrorPage(),
      ),
      GoRoute(
        path: '/${RouteNames.notFoundError}',
        name: RouteNames.notFoundError,
        builder: (context, state) => const NotFoundErrorPage(),
      ),
    ],

    /// Error handling
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('❌ Halaman tidak ditemukan'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Kembali ke Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );

  /// Build dashboard sesuai role
  static Widget _buildDashboardByRole(UserRole role) {
    switch (role) {
      case UserRole.owner:
      case UserRole.manager:
        return const OwnerManagerDashboard();
      case UserRole.cashier:
        return const CashierDashboard();
      case UserRole.surveyor:
      case UserRole.deskCollector:
      case UserRole.fieldCollector:
        return const SurveyorCollectorDashboard();
      case UserRole.marketing:
        return const CustomerDashboard(); // Placeholder
      case UserRole.customer:
        return const CustomerDashboard();
    }
  }
}

/// Error Pages
class UnauthorizedErrorPage extends StatelessWidget {
  const UnauthorizedErrorPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            const Text(
              'Akses Ditolak',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('Anda tidak memiliki akses ke halaman ini.'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Kembali'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotFoundErrorPage extends StatelessWidget {
  const NotFoundErrorPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.question_mark, size: 64, color: Colors.grey),
            const SizedBox(height: 16),
            const Text(
              'Halaman Tidak Ditemukan',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text('404 - Route tidak tersedia'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Kembali ke Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
