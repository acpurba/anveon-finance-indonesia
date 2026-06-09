// lib/config/router/route_guards.dart

import 'package:flutter/material.dart';
import '../../core/models/user_role.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/bloc/auth_state.dart';

/// Guard untuk melindungi route dari akses unauthorized
class RouteGuards {
  static bool canAccessDashboard(AuthState state) {
    return state is AuthAuthenticated;
  }

  static bool canAccessManagementDashboard(AuthState state) {
    if (state is! AuthAuthenticated) return false;
    return state.user.role.isManagement;
  }

  static bool canAccessCashierFeatures(AuthState state) {
    if (state is! AuthAuthenticated) return false;
    return state.user.role == UserRole.cashier;
  }

  static bool canAccessFieldFeatures(AuthState state) {
    if (state is! AuthAuthenticated) return false;
    return state.user.role.isCollector;
  }

  static bool canAccessCustomerFeatures(AuthState state) {
    if (state is! AuthAuthenticated) return false;
    return state.user.role == UserRole.customer;
  }

  static bool canAccessMarketingFeatures(AuthState state) {
    if (state is! AuthAuthenticated) return false;
    return state.user.role == UserRole.marketing;
  }

  /// Helper untuk redirect route berdasarkan role
  static String getRoleDashboardRoute(UserRole role) {
    switch (role) {
      case UserRole.owner:
      case UserRole.manager:
        return '/dashboard/owner-manager';
      case UserRole.cashier:
        return '/dashboard/cashier';
      case UserRole.surveyor:
      case UserRole.deskCollector:
      case UserRole.fieldCollector:
        return '/dashboard/surveyor-collector';
      case UserRole.marketing:
        return '/dashboard/marketing'; // Belum dibuat
      case UserRole.customer:
        return '/dashboard/customer';
    }
  }
}
