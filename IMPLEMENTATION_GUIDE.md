# IMPLEMENTATION GUIDE - Aplikasi Koperasi Flutter

## 📱 RINGKASAN PROJECT

Aplikasi mobile untuk manajemen koperasi harian/mingguan dengan 8 role user. Menggunakan:
- **Architecture**: Clean Architecture + Feature-First
- **State Management**: BLoC
- **Routing**: GoRouter dengan Role-Based Navigation
- **Authentication**: JWT Token + Role-Based Access Control

---

## 🎯 FLOW APLIKASI

### Authentication Flow
```
Splash Screen (check session)
    ↓
├─ Session tersimpan → Go to Dashboard (sesuai role)
└─ Session tidak ada → Go to Login Page
    ↓
Login dengan email/password
    ↓
API Response: JWT Token + User Data + Role
    ↓
Simpan ke: Secure Storage (token) + SharedPreferences (user)
    ↓
BLoC emit AuthAuthenticated(user)
    ↓
GoRouter redirect ke Dashboard sesuai role
```

### Navigation Rules (Role-Based Routing)
```
Owner/Manager
├─ /dashboard/owner-manager
├─ /branches
└─ /analytics

Kasir
├─ /dashboard/cashier
├─ /transaction/incoming
├─ /transaction/history
└─ /transaction/report

Surveyor/Collector
├─ /dashboard/surveyor-collector
├─ /verification/tasks
└─ /verification/detail/:id

Customer
├─ /dashboard/customer
├─ /loan-info
└─ /payment-history

Semua Role
├─ /profile
├─ /splash
└─ /login
```

---

## 📂 STRUKTUR FILE YANG SUDAH DIBUAT

### Core Layer (Shared)
```
core/
├── models/
│   └── user_role.dart              ✅ Enum untuk 8 roles
├── error/
│   └── failures.dart               ✅ Error handling
├── network/
│   ├── dio_client.dart             ✅ HTTP client config
│   └── interceptors.dart           ✅ JWT token handling
├── service_locator.dart            ✅ GetIt dependency injection
└── theme/
    └── app_theme.dart              ✅ Global theme
```

### Features - Auth
```
features/auth/
├── domain/
│   ├── entities/
│   │   ├── user_entity.dart        ✅
│   │   └── auth_token_entity.dart  ✅
│   ├── repositories/
│   │   └── auth_repository.dart    ✅ Abstract
│   └── usecases/
│       ├── login_usecase.dart      ✅
│       ├── logout_usecase.dart     ✅
│       └── get_current_user_usecase.dart ✅
├── data/
│   ├── datasources/
│   │   ├── auth_local_datasource.dart  ✅
│   │   └── auth_remote_datasource.dart ✅
│   ├── models/
│   │   └── login_response_model.dart   ✅
│   └── repositories/
│       └── auth_repository_impl.dart   ✅ Implementation
└── presentation/
    ├── bloc/
    │   ├── auth_bloc.dart          ✅
    │   ├── auth_event.dart         ✅
    │   └── auth_state.dart         ✅
    └── pages/
        ├── login_page.dart         ✅
        └── splash_page.dart        ✅
```

### Features - Dashboard
```
features/dashboard/
├── presentation/
│   ├── bloc/
│   │   ├── dashboard_bloc.dart     ✅
│   │   ├── dashboard_event.dart    ✅
│   │   └── dashboard_state.dart    ✅
│   └── pages/
│       ├── owner_manager_dashboard.dart    ✅
│       ├── cashier_dashboard.dart          ✅
│       ├── surveyor_collector_dashboard.dart ✅
│       └── customer_dashboard.dart         ✅
```

### Other Features
```
features/
├── profile/
│   └── presentation/pages/
│       └── profile_page.dart       ✅
└── transaction/
    └── presentation/pages/
        └── incoming_transaction_page.dart ✅
```

### Config & Setup
```
config/
├── router/
│   ├── app_router.dart             ✅ GoRouter config
│   ├── route_names.dart            ✅ Route constants
│   └── route_guards.dart           ✅ Access control
└── theme/
    └── app_theme.dart              ✅

main.dart                           ✅ App entry point
pubspec.yaml                        ✅ Dependencies
```

---

## 🚀 CARA MENGGUNAKAN KODE

### 1. Setup Project Baru
```bash
flutter create koperasi_app
cd koperasi_app

# Copy pubspec.yaml dari file yang sudah dibuat
# Run dependencies
flutter pub get
```

### 2. Struktur Folder
```bash
lib/
├── config/
├── core/
├── features/
│   ├── auth/
│   ├── dashboard/
│   ├── profile/
│   ├── transaction/
│   └── verification/ (TODO)
└── main.dart
```

### 3. Implementasi Step-by-Step

#### Step 1: Setup Dependency Injection
```dart
// main.dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();  // Setup di sini
  runApp(const MyApp());
}
```

#### Step 2: Register BLoCs di app
```dart
// main.dart - MultiBlocProvider
MultiBlocProvider(
  providers: [
    BlocProvider<AuthBloc>(create: (context) => getIt<AuthBloc>()),
    BlocProvider<DashboardBloc>(create: (context) => DashboardBloc()),
  ],
  child: MaterialApp.router(
    routerConfig: AppRouter(getIt<AuthBloc>()).router,
  ),
)
```

#### Step 3: Setup GoRouter
Router otomatis mengarahkan user ke dashboard sesuai role:
```dart
// config/router/app_router.dart
redirect: (context, state) {
  final authState = authBloc.state;
  
  if (authState is AuthAuthenticated) {
    // Redirect ke dashboard sesuai role
    return RouteGuards.getRoleDashboardRoute(authState.user.role);
  }
  
  if (authState is AuthUnauthenticated) {
    return '/${RouteNames.login}';
  }
}
```

#### Step 4: Login Flow
```dart
// Dari login_page.dart
context.read<AuthBloc>().add(
  AuthLoginRequested(email: email, password: password),
);

// BLoC process:
// 1. Call LoginUsecase
// 2. LoginUsecase call AuthRepository.login()
// 3. AuthRepository: call API → save token & user locally
// 4. Emit AuthAuthenticated(user)
// 5. GoRouter redirect otomatis ke dashboard
```

---

## 🔐 KEAMANAN - JWT Token Handling

### Token Storage
```dart
// Aman di FlutterSecureStorage
- access_token     (secure)
- refresh_token    (secure)
- expires_at       (SharedPreferences)
```

### Token di Request
```dart
// Interceptor otomatis menambahkan ke header
GET /api/v1/dashboard
Authorization: Bearer eyJhbGciOiJIUzI1NiIs...
```

### Token Refresh (TODO)
```dart
// Saat token hampir expired, otomatis refresh:
1. Check isExpiringSoon di TokenEntity
2. Call refreshToken(refreshToken)
3. Save new token
4. Retry original request
```

---

## 👥 ROLE-BASED ACCESS EXAMPLES

### Owner/Manager Dashboard
```dart
// owner_manager_dashboard.dart
- Ringkasan transaksi harian
- Performa semua cabang
- Total anggota & pinjaman
- Analytics charts
```

### Kasir Dashboard
```dart
// cashier_dashboard.dart
- Total uang masuk hari ini
- Jumlah transaksi
- Input uang masuk button
- Riwayat transaksi terbaru
```

### Surveyor/Collector Dashboard
```dart
// surveyor_collector_dashboard.dart
- Daftar tugas verifikasi
- Status: Baru, Diproses, Selesai
- Task cards dengan alamat
- FAB untuk tambah task baru
```

### Customer Dashboard
```dart
// customer_dashboard.dart
- Sisa pinjaman (progress bar)
- Tunggakan pembayaran
- Jadwal pembayaran berikutnya
- Riwayat pembayaran (6+ bulan)
```

---

## 📝 API INTEGRATION CHECKLIST

### Login Endpoint
```
POST /api/v1/auth/login
Body: {
  "email": "owner@koperasi.com",
  "password": "password123"
}

Response: {
  "user": {
    "id": "usr_001",
    "email": "owner@koperasi.com",
    "full_name": "Budi Santoso",
    "phone_number": "08123456789",
    "role": "owner",
    "branch_id": "br_001",
    "branch_name": "Cabang Pusat",
    "is_active": true,
    "created_at": "2024-01-01T00:00:00Z"
  },
  "token": {
    "access_token": "eyJhbGc...",
    "refresh_token": "eyJhbGc...",
    "expires_in": 3600
  }
}
```

### Other Endpoints (TODO - Implement)
```
GET  /api/v1/dashboard/owner    - Analytics data
GET  /api/v1/dashboard/cashier  - Transaction summary
GET  /api/v1/tasks              - Surveyor tasks
POST /api/v1/auth/logout        - Logout
POST /api/v1/auth/refresh-token - Refresh JWT
```

---

## 🧪 TESTING PREPARATION

### Unit Tests
```dart
// test/features/auth/auth_bloc_test.dart
- Test login success
- Test login failure
- Test logout
- Test token refresh
```

### Widget Tests
```dart
// test/features/dashboard/pages/owner_manager_dashboard_test.dart
- Test dashboard renders correctly
- Test navigation
- Test BLoC integration
```

### Integration Tests
```
// integration_test/app_test.dart
- Full login flow
- Navigation between roles
- Token refresh flow
```

---

## 📦 BUILD & DEPLOYMENT

### Development Build
```bash
flutter run --flavor dev
```

### Release Build
```bash
flutter build apk --release
flutter build ios --release
```

### Environment Config
```dart
// lib/main_dev.dart   - DioClient.baseUrl = dev API
// lib/main_prod.dart  - DioClient.baseUrl = prod API
```

---

## ⚠️ TODO - Fitur Belum Diimplementasi

- [ ] Refresh token otomatis
- [ ] Offline mode (local database)
- [ ] Image upload (profile/task photos)
- [ ] Geolocation tracking (Surveyor)
- [ ] PDF report generation
- [ ] Push notifications
- [ ] Multi-language support
- [ ] Dark mode
- [ ] Biometric authentication
- [ ] Complete data layer untuk dashboard, transaction, verification
- [ ] Unit & integration tests

---

## 🔍 FILE PENTING YANG HARUS DIPAHAMI

1. **auth_bloc.dart** - Business logic untuk auth
2. **app_router.dart** - Navigation & access control
3. **auth_repository_impl.dart** - Integration API + Local Storage
4. **service_locator.dart** - Dependency setup
5. **main.dart** - App entry point

---

## 💡 TIPS & BEST PRACTICES

### 1. Menambah Role Baru
```dart
// core/models/user_role.dart
enum UserRole {
  // ... existing
  newRole,  // Add here
}

// config/router/route_guards.dart
static String getRoleDashboardRoute(UserRole role) {
  // ... add case untuk new role
}

// config/router/app_router.dart
// Add route untuk dashboard baru
```

### 2. Menambah Feature Baru
```
features/feature_name/
├── data/
├── domain/
└── presentation/
```

### 3. Error Handling
```dart
// Selalu gunakan Either<Failure, Success> pattern
return Left(ServerFailure('Error message'));
return Right(successData);
```

### 4. Navigation
```dart
// Jangan gunakan Navigator.push, gunakan GoRouter
context.push('/path');  // Push screen
context.go('/path');    // Replace current screen
```

---

## 🎓 LEARNING PATH

1. Pahami role enum dan access control
2. Pahami auth flow: login → token save → BLoC state
3. Pahami GoRouter redirect logic untuk role-based routing
4. Pahami BLoC pattern (event → state)
5. Pahami dependency injection dengan GetIt
6. Implementasi feature lain mengikuti pattern yang sama

---

## 🤝 NEXT STEPS

1. **Setup Flutter project** dengan dependencies dari pubspec.yaml
2. **Copy semua file** ke folder lib sesuai struktur
3. **Update NestJS API base URL** di dio_client.dart
4. **Test login** dengan role berbeda
5. **Implement data layer** untuk dashboard, transaction, verification
6. **Add unit & widget tests**
7. **Deploy ke production**

---

**Good luck! 🚀**

Semua file sudah siap untuk digunakan. Ikuti structure yang sudah dibuat dan pastikan flow authentication & role-based routing sudah benar sebelum menambah feature lain.
