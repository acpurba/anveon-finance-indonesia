# Panduan Arsitektur Flutter - Aplikasi Koperasi Harian/Mingguan

## 1. STRUKTUR FOLDER (Clean Architecture + Feature-First)

```
lib/
├── config/                           # Konfigurasi global
│   ├── router/
│   │   ├── app_router.dart          # GoRouter configuration
│   │   ├── route_names.dart         # Nama route constants
│   │   └── route_guards.dart        # Route protection logic
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_text_styles.dart
│   │   └── app_theme.dart
│   └── constants/
│       ├── api_endpoints.dart
│       └── app_constants.dart
│
├── core/                             # Kode bersama semua features
│   ├── error/
│   │   ├── exceptions.dart
│   │   └── failures.dart
│   ├── network/
│   │   ├── dio_client.dart          # HTTP client configuration
│   │   └── interceptors.dart        # Token handling
│   ├── local_storage/
│   │   ├── local_storage_service.dart
│   │   └── secure_storage_service.dart  # Menyimpan JWT
│   ├── models/
│   │   ├── base_response.dart
│   │   └── pagination_model.dart
│   └── extensions/
│       ├── context_extensions.dart
│       ├── string_extensions.dart
│       └── date_extensions.dart
│
├── features/                         # Per-fitur modularity
│   │
│   ├── auth/                         # Feature: Authentication
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── auth_local_datasource.dart      # Local storage
│   │   │   │   └── auth_remote_datasource.dart     # API calls
│   │   │   ├── models/
│   │   │   │   ├── login_request_model.dart
│   │   │   │   └── login_response_model.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── user_entity.dart                # User + Role
│   │   │   │   └── auth_token_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── auth_repository.dart            # Abstract
│   │   │   └── usecases/
│   │   │       ├── login_usecase.dart
│   │   │       ├── logout_usecase.dart
│   │   │       └── get_current_user_usecase.dart
│   │   ├── presentation/
│   │   │   ├── bloc/
│   │   │   │   ├── auth_bloc.dart
│   │   │   │   ├── auth_event.dart
│   │   │   │   └── auth_state.dart
│   │   │   ├── pages/
│   │   │   │   ├── login_page.dart
│   │   │   │   └── splash_page.dart
│   │   │   └── widgets/
│   │   │       ├── login_form.dart
│   │   │       └── loading_indicator.dart
│   │   └── auth_feature.dart         # Feature barrel export
│   │
│   ├── dashboard/                    # Feature: Dashboard
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── dashboard_remote_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── dashboard_summary_model.dart
│   │   │   └── repositories/
│   │   │       └── dashboard_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── dashboard_summary_entity.dart
│   │   │   ├── repositories/
│   │   │   │   └── dashboard_repository.dart
│   │   │   └── usecases/
│   │   │       └── get_dashboard_summary_usecase.dart
│   │   ├── presentation/
│   │   │   ├── bloc/
│   │   │   │   ├── dashboard_bloc.dart
│   │   │   │   ├── dashboard_event.dart
│   │   │   │   └── dashboard_state.dart
│   │   │   ├── pages/
│   │   │   │   ├── owner_manager_dashboard.dart
│   │   │   │   ├── cashier_dashboard.dart
│   │   │   │   ├── surveyor_collector_dashboard.dart
│   │   │   │   └── customer_dashboard.dart
│   │   │   └── widgets/
│   │   │       ├── analytics_card.dart
│   │   │       ├── transaction_list.dart
│   │   │       └── branch_selector.dart
│   │   └── dashboard_feature.dart
│   │
│   ├── transaction/                  # Feature: Transaksi
│   │   ├── data/
│   │   ├── domain/
│   │   ├── presentation/
│   │   └── transaction_feature.dart
│   │
│   ├── verification/                 # Feature: Verifikasi (Surveyor)
│   │   ├── data/
│   │   ├── domain/
│   │   ├── presentation/
│   │   └── verification_feature.dart
│   │
│   ├── profile/                      # Feature: Profil User
│   │   ├── data/
│   │   ├── domain/
│   │   ├── presentation/
│   │   └── profile_feature.dart
│   │
│   └── ...                           # Feature lainnya
│
├── main.dart
├── main_dev.dart                     # Untuk environment berlainan
└── main_prod.dart

pubspec.yaml
```

---

## 2. ROLE-BASED ACCESS SYSTEM

### 2.1 User Roles Enum
```dart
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

  bool get isManagement => this == owner || this == manager;
  bool get isCollector => this == surveyor || this == deskCollector || this == fieldCollector;
  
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
```

---

## 3. FLOW AUTHENTICATION & ROLE-BASED ROUTING

### Login Flow:
1. User input email + password
2. API login -> response berisi JWT token + user role
3. Token disimpan di Secure Storage
4. User data + role disimpan di BLoC State
5. GoRouter detect state change -> redirect ke dashboard sesuai role

### Routing Logic:
- **splash_page** (check if user already login)
  - ✓ Sudah login → check role → go to dashboard
  - ✗ Belum login → go to login_page

- **login_page** (authenticate)
  - Success → go to dashboard (role-aware)
  - Error → show error message

- **dashboard**
  - Owner/Manager → OwnerManagerDashboard
  - Cashier → CashierDashboard
  - Surveyor/Collector → SurveyorCollectorDashboard
  - Customer → CustomerDashboard

---

## 4. KEY TECHNOLOGIES

✅ **State Management**: BLoC (clean, testable, recommended by Google)
✅ **Routing**: GoRouter (declarative, modern, type-safe)
✅ **HTTP Client**: Dio + Interceptors
✅ **Local Storage**: GetStorage / shared_preferences
✅ **Secure Storage**: flutter_secure_storage (untuk JWT)
✅ **DI**: GetIt (simple, fast)

---

## 5. IMPLEMENTATION CHECKLIST

- [ ] Setup pubspec.yaml dengan dependencies
- [ ] Create auth feature dengan login logic
- [ ] Setup GoRouter dengan role-aware routing
- [ ] Create dashboard features untuk setiap role
- [ ] Setup JWT token handling di interceptor
- [ ] Create route guards untuk protected routes
- [ ] Setup theme & styling global
- [ ] Error handling & logging
- [ ] Testing setup (unit test, widget test)

