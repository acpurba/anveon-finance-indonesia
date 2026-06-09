# ROLE-BASED ROUTING ARCHITECTURE DIAGRAM

## 1. AUTHENTICATION FLOW DIAGRAM

```
┌─────────────────────────────────────────────────────────────────┐
│                    APP START                                     │
└─────────────────────────────────────────────────────────────────┘
                              ↓
        ┌──────────────────────────────────────┐
        │   setupServiceLocator()              │
        │ - Init Dio client                    │
        │ - Register repositories              │
        │ - Register use cases                 │
        │ - Register BLoCs                     │
        └──────────────────────────────────────┘
                              ↓
        ┌──────────────────────────────────────┐
        │     AuthBloc.add(AuthInitialize)     │
        │  Cek apakah user sudah login         │
        └──────────────────────────────────────┘
                              ↓
                    ┌─────────┴──────────┐
                    ↓                    ↓
           Token exists?         Token not exists?
                    │                    │
                    ↓                    ↓
        emit AuthAuthenticated  emit AuthUnauthenticated
                    │                    │
                    ↓                    ↓
    Redirect ke Dashboard      Redirect ke Login
       (sesuai role)           ────────────────────
                                        ↓
                        ┌───────────────────────────┐
                        │   User Input Login Form   │
                        │ - Email & Password        │
                        └───────────────────────────┘
                                        ↓
                        AuthBloc.add(AuthLoginRequested)
                                        ↓
        ┌───────────────────────────────────────────────────────┐
        │             LOGIN USECASE PROCESS                     │
        │  1. AuthRepository.login(email, password)             │
        │  2. AuthRemoteDataSource.login(API call)              │
        │  3. Parse response → LoginResponseModel               │
        │  4. Save token to Secure Storage                      │
        │  5. Save user to SharedPreferences                    │
        │  6. Return UserEntity                                 │
        └───────────────────────────────────────────────────────┘
                              ↓
                  ┌─────────────────────────┐
                  │ emit AuthAuthenticated  │
                  │      (with UserEntity)  │
                  └─────────────────────────┘
                              ↓
        GoRouter.redirect() → Check user.role
                              ↓
                    ┌─────────────────┐
                    │  ROLE ROUTING   │
                    └─────────────────┘
                              ↓
        ┌─────────────────────┼─────────────────────┐
        ↓                     ↓                     ↓
    Owner/Manager          Kasir            Surveyor/Collector
        ↓                     ↓                     ↓
  /dashboard/             /dashboard/          /dashboard/
  owner-manager           cashier            surveyor-collector
        ↓                     ↓                     ↓
OwnerManagerDashboard   CashierDashboard   SurveyorCollectorDashboard
```

---

## 2. GOROUTER REDIRECT LOGIC

```
GoRouter.redirect()
  ├─ Check AuthBloc state
  │  ├─ AuthInitial/Loading → Stay on Splash
  │  │
  │  ├─ AuthAuthenticated
  │  │  ├─ Currently on /login or /splash?
  │  │  │  └─ Yes → Redirect to role dashboard
  │  │  │
  │  │  └─ Check role-based access
  │  │     ├─ isManagement() && accessing cashier route? → /unauthorized-error
  │  │     ├─ isCashier() && accessing collector route? → /unauthorized-error
  │  │     └─ isCashier() && accessing management route? → /unauthorized-error
  │  │
  │  └─ AuthUnauthenticated/Error
  │     ├─ Currently on /login or /splash?
  │     │  └─ Yes → Allow (stay)
  │     │
  │     └─ On any other route?
  │        └─ Redirect to /login
```

---

## 3. USER ROLE & PERMISSION MATRIX

```
┌──────────────────┬────────────┬─────────────┬──────────┬─────────────┐
│ Role             │ Dashboard  │ Transaction │ Collect  │ Management  │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Owner            │ Analytics  │ View Only   │ ✗        │ ✓ FULL      │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Manager          │ Analytics  │ View Only   │ ✗        │ ✓ LIMITED   │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Kasir            │ Summary    │ ✓ CREATE    │ ✗        │ ✗           │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Surveyor         │ Tasks      │ ✗           │ ✓ Field  │ ✗           │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Desk Collector   │ Tasks      │ ✗           │ ✓ Office │ ✗           │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Field Collector  │ Tasks      │ ✗           │ ✓ Field  │ ✗           │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Marketing        │ Custom     │ ✗           │ ✗        │ ✗           │
├──────────────────┼────────────┼─────────────┼──────────┼─────────────┤
│ Customer (Nasabah)│ Loan Info  │ View Only   │ ✗        │ ✗           │
└──────────────────┴────────────┴─────────────┴──────────┴─────────────┘
```

---

## 4. BLoC STATE FLOW

```
             AuthInitial
                  ↓
         AuthBloc.add(AuthInitialize)
                  ↓
         ┌─────────────────────────────┐
         │ Check local storage         │
         │ for saved user/token        │
         └─────────────────────────────┘
                  ↓
        ┌─────────┴──────────┐
        ↓                    ↓
    Token found?         No token
        │                    │
        ↓                    ↓
    emit Authenticated    emit Unauthenticated
        ↓                    ↓
        │           ┌─────────────────────────┐
        │           │ User on Login Page:     │
        │           │ add(AuthLoginRequested) │
        │           └─────────────────────────┘
        │                    ↓
        │           emit AuthLoading
        │                    ↓
        │   ┌────────────────────────────┐
        │   │ Call Repository.login()    │
        │   │ API call                   │
        │   └────────────────────────────┘
        │              ↓
        │         ┌────┴────┐
        │         ↓         ↓
        │     Success    Error
        │         │         │
        │         ↓         ↓
        │    emit Auth  emit Auth
        │    Authenticated  Error
        ↓
    GoRouter.redirect()
         ↓
    Go to Dashboard
```

---

## 5. REPOSITORY PATTERN (Clean Architecture)

```
┌────────────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                          │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  AuthBloc (Event-Driven)                                 │  │
│  │  - Manages auth state                                    │  │
│  │  - Calls LoginUsecase                                    │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                         ↑↓
┌────────────────────────────────────────────────────────────────┐
│                     DOMAIN LAYER                               │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  LoginUsecase (Business Logic)                           │  │
│  │  - Parameter validation                                  │  │
│  │  - Calls AuthRepository (abstract)                       │  │
│  │  - Returns Either<Failure, UserEntity>                   │  │
│  └──────────────────────────────────────────────────────────┘  │
│                         ↑↓                                      │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  AuthRepository (Abstract)                               │  │
│  │  - Interface only                                        │  │
│  │  - No implementation                                     │  │
│  └──────────────────────────────────────────────────────────┘  │
└────────────────────────────────────────────────────────────────┘
                         ↑↓
┌────────────────────────────────────────────────────────────────┐
│                     DATA LAYER                                 │
│  ┌──────────────────────────────────────────────────────────┐  │
│  │  AuthRepositoryImpl (Implementation)                      │  │
│  │  - Orchestrate data sources                              │  │
│  │  - Handle errors & caching                               │  │
│  │  - Convert models to entities                            │  │
│  └──────────────────────────────────────────────────────────┘  │
│           ↑↓                            ↑↓                      │
│  ┌──────────────────────────┐  ┌──────────────────────────┐    │
│  │ AuthLocalDataSource      │  │ AuthRemoteDataSource     │    │
│  │ (SharedPreferences,      │  │ (Dio HTTP Client)        │    │
│  │  FlutterSecureStorage)   │  │ - API calls              │    │
│  │ - Save token             │  │ - Parse JSON response    │    │
│  │ - Load user              │  │ - Error handling         │    │
│  └──────────────────────────┘  └──────────────────────────┘    │
│           ↓                              ↓                      │
│      Local DB                      Remote API (NestJS)         │
└────────────────────────────────────────────────────────────────┘
```

---

## 6. NAVIGATION TREE

```
App
├─ SplashPage
│  ├─ [Check Token]
│  └─ Redirect to:
│     ├─ LoginPage (if no token)
│     └─ Dashboard (if token exists)
│
├─ LoginPage
│  └─ Success → Redirect to Dashboard
│
├─ Dashboard
│  ├─ /dashboard/owner-manager (Owner, Manager)
│  │  ├─ Analytics Cards
│  │  ├─ Branch Performance
│  │  ├─ Recent Transactions
│  │  └─ Routes:
│  │     ├─ /profile
│  │     ├─ /branches
│  │     └─ /branches/:id
│  │
│  ├─ /dashboard/cashier (Kasir)
│  │  ├─ Today Summary
│  │  ├─ Quick Actions
│  │  ├─ Recent Transactions
│  │  └─ Routes:
│  │     ├─ /transaction/incoming
│  │     ├─ /transaction/history
│  │     └─ /profile
│  │
│  ├─ /dashboard/surveyor-collector (Surveyor, Collectors)
│  │  ├─ Task Status
│  │  ├─ Task List
│  │  ├─ Verification Done
│  │  └─ Routes:
│  │     ├─ /verification/tasks
│  │     ├─ /verification/:id
│  │     └─ /profile
│  │
│  └─ /dashboard/customer (Customer)
│     ├─ Sisa Pinjaman
│     ├─ Tunggakan
│     ├─ Next Payment
│     ├─ Payment History
│     └─ Routes:
│        ├─ /loan-info
│        ├─ /payment-history
│        └─ /profile
│
├─ /profile
│  ├─ User Info
│  ├─ Edit Profile
│  └─ Logout
│
├─ /transaction/*
│  └─ Transaction management
│
├─ /verification/*
│  └─ Verification tasks
│
└─ Error Pages
   ├─ /unauthorized-error (403)
   └─ /not-found-error (404)
```

---

## 7. TOKEN FLOW WITH INTERCEPTOR

```
┌─────────────────┐
│ HTTP Request    │
└────────┬────────┘
         ↓
┌─────────────────────────────────────────────┐
│ TokenInterceptor.onRequest()                │
│ ┌───────────────────────────────────────┐   │
│ │ 1. Read token from SecureStorage      │   │
│ │ 2. Add to Authorization header        │   │
│ │ 3. GET /dashboard                     │   │
│ │    Authorization: Bearer {token}      │   │
│ └───────────────────────────────────────┘   │
└─────────────┬───────────────────────────────┘
              ↓
        ┌─────────────┐
        │ NestJS API  │
        └────┬────────┘
             ↓
      ┌──────────────┐
      │ Status Code? │
      └──────┬───────┘
        ┌────┴────────────────┐
        ↓                     ↓
    200 OK             401 Unauthorized
    (Success)          (Token Expired)
        ↓                     ↓
    Return Data      ┌─────────────────────┐
                     │ ErrorInterceptor    │
                     │ Handle 401:         │
                     │ - Token expired     │
                     │ - Need to:          │
                     │  1. Try refresh_token
                     │  2. Or redirect login│
                     └─────────────────────┘
```

---

## 8. DEPENDENCY INJECTION GRAPH

```
GetIt.instance

├─ SharedPreferences
│
├─ FlutterSecureStorage
│
├─ Dio (HTTP Client)
│  └─ + Interceptors
│     ├─ TokenInterceptor
│     ├─ LoggingInterceptor
│     └─ ErrorInterceptor
│
├─ AuthLocalDataSource
│  └─ depends on: SharedPreferences, SecureStorage
│
├─ AuthRemoteDataSource
│  └─ depends on: Dio
│
├─ AuthRepository (impl)
│  └─ depends on: LocalDataSource, RemoteDataSource
│
├─ Usecases
│  ├─ LoginUsecase → depends on: AuthRepository
│  ├─ LogoutUsecase → depends on: AuthRepository
│  └─ GetCurrentUserUsecase → depends on: AuthRepository
│
└─ AuthBloc
   └─ depends on: LoginUsecase, LogoutUsecase, GetCurrentUserUsecase
```

---

**Diagram ini membantu visualisasi seluruh flow. Untuk implementasi detail, lihat file-file Dart yang sudah dibuat! 🎯**
