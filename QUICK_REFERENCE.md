# QUICK REFERENCE - Copy-Paste Code Snippets

## 1️⃣ SETUP MAIN.DART (COPY PASTE)

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/service_locator.dart';
import 'config/router/app_router.dart';
import 'config/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/dashboard/presentation/bloc/dashboard_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (context) => getIt<AuthBloc>()),
        BlocProvider<DashboardBloc>(create: (context) => DashboardBloc()),
      ],
      child: MaterialApp.router(
        title: 'Aplikasi Koperasi',
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        routerConfig: AppRouter(getIt<AuthBloc>()).router,
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}
```

---

## 2️⃣ MENGGUNAKAN AUTH BLOC - LOGIN

```dart
// Di login_page.dart atau form
context.read<AuthBloc>().add(
  AuthLoginRequested(
    email: emailController.text,
    password: passwordController.text,
  ),
);

// Listen state changes
BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthAuthenticated) {
      // Success - GoRouter akan redirect otomatis
      context.go('/dashboard');
    } else if (state is AuthError) {
      // Error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
)
```

---

## 3️⃣ MENGGUNAKAN AUTH BLOC - LOGOUT

```dart
// Di profile page atau settings
context.read<AuthBloc>().add(const AuthLogoutRequested());

// State listener
BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthUnauthenticated) {
      // Automatically redirected to login by GoRouter
      context.go('/login');
    }
  },
)
```

---

## 4️⃣ MENGAKSES CURRENT USER

```dart
// Ambil current user dari AuthBloc
BlocBuilder<AuthBloc, AuthState>(
  builder: (context, state) {
    if (state is AuthAuthenticated) {
      final user = state.user;
      return Text('Hello, ${user.fullName}!');
    }
    return const SizedBox();
  },
)

// Atau langsung akses
final authState = context.read<AuthBloc>().state;
if (authState is AuthAuthenticated) {
  print(authState.user.role.displayName);
}
```

---

## 5️⃣ CHECK ROLE & CONDITIONAL UI

```dart
// Check if admin
if (state.user.role.isManagement) {
  // Show admin features
}

// Check specific role
switch (state.user.role) {
  case UserRole.owner:
    return const OwnerDashboard();
  case UserRole.cashier:
    return const CashierDashboard();
  case UserRole.customer:
    return const CustomerDashboard();
  default:
    return const SizedBox();
}

// Check permissions
bool canAccessFeature = state.user.role.isCollector;
```

---

## 6️⃣ ROUTING - NAVIGATE

```dart
// Push (tambah ke stack)
context.push('/profile');

// Go (replace current)
context.go('/dashboard');

// Go dengan parameter
context.go('/verification/123');

// Pop back
context.pop();

// GoNamed (using route name)
context.goNamed(RouteNames.profile);
```

---

## 7️⃣ DASHBOARD BLOC - FETCH DATA

```dart
// Trigger fetch data
BlocProvider(
  create: (context) => DashboardBloc()
    ..add(const DashboardDataRequested()),
)

// Listen loading
BlocBuilder<DashboardBloc, DashboardState>(
  builder: (context, state) {
    if (state is DashboardLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (state is DashboardLoaded) {
      final summary = state.summary;
      return Text('Total: ${summary.totalMembers}');
    }
    
    if (state is DashboardError) {
      return Text('Error: ${state.message}');
    }
    
    return const SizedBox();
  },
)
```

---

## 8️⃣ API CALL DENGAN DIO

```dart
// Di AuthRemoteDataSource
final response = await dio.post(
  '/auth/login',
  data: {
    'email': email,
    'password': password,
  },
);

// Token otomatis ditambahkan di interceptor
// Hasil: Authorization: Bearer {token}
```

---

## 9️⃣ SHOW ERROR SNACKBAR

```dart
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    content: const Text('Login failed'),
    backgroundColor: Colors.red,
    duration: const Duration(seconds: 3),
  ),
);
```

---

## 🔟 SHOW DIALOG

```dart
showDialog(
  context: context,
  builder: (context) => AlertDialog(
    title: const Text('Logout?'),
    content: const Text('Yakin ingin logout?'),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(
        onPressed: () {
          context.read<AuthBloc>().add(const AuthLogoutRequested());
          Navigator.pop(context);
        },
        child: const Text('Logout'),
      ),
    ],
  ),
);
```

---

## 1️⃣1️⃣ SAFE NAVIGATION (dengan null check)

```dart
// Safe check state
final authState = context.read<AuthBloc>().state;
if (authState case AuthAuthenticated(:final user)) {
  print(user.fullName);
}

// Or traditional
if (authState is AuthAuthenticated) {
  final user = (authState as AuthAuthenticated).user;
  print(user.fullName);
}
```

---

## 1️⃣2️⃣ TEXT FORM FIELD VALIDATION

```dart
TextFormField(
  controller: emailController,
  decoration: InputDecoration(
    labelText: 'Email',
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
  ),
  validator: (value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!value.contains('@')) {
      return 'Email tidak valid';
    }
    return null;
  },
)
```

---

## 1️⃣3️⃣ LOADING BUTTON

```dart
BlocBuilder<AuthBloc, AuthState>(
  builder: (context, state) {
    final isLoading = state is AuthLoading;
    
    return ElevatedButton(
      onPressed: isLoading ? null : _handleLogin,
      child: isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Login'),
    );
  },
)
```

---

## 1️⃣4️⃣ CARD DENGAN SHADOW

```dart
Card(
  elevation: 4,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(12),
  ),
  child: Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      children: [
        // Content
      ],
    ),
  ),
)
```

---

## 1️⃣5️⃣ LIST VIEW DENGAN SHIMMER (Future)

```dart
ListView.builder(
  itemCount: 5,
  itemBuilder: (context, index) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text('${index + 1}')),
        title: const Text('Item'),
        subtitle: const Text('Description'),
        trailing: const Icon(Icons.arrow_forward),
      ),
    );
  },
)
```

---

## 1️⃣6️⃣ APPBAR DENGAN AVATAR

```dart
AppBar(
  title: const Text('Dashboard'),
  actions: [
    BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return Padding(
            padding: const EdgeInsets.all(8),
            child: GestureDetector(
              onTap: () => context.push('/profile'),
              child: CircleAvatar(
                child: Text(state.user.fullName[0]),
              ),
            ),
          );
        }
        return const SizedBox();
      },
    ),
  ],
)
```

---

## 1️⃣7️⃣ REFRESH DATA

```dart
// Di dashboard
RefreshIndicator(
  onRefresh: () async {
    context.read<DashboardBloc>().add(const DashboardRefreshed());
  },
  child: ListView(
    children: [...],
  ),
)
```

---

## 1️⃣8️⃣ CONDITIONAL NAVIGATION BASED ON ROLE

```dart
// Di splash atau setelah login
final route = RouteGuards.getRoleDashboardRoute(user.role);
context.go(route);

// Result:
// owner → /dashboard/owner-manager
// cashier → /dashboard/cashier
// surveyor → /dashboard/surveyor-collector
// customer → /dashboard/customer
```

---

## 1️⃣9️⃣ SAFE TEXT (No null error)

```dart
// Display user name safely
Text(user.fullName ?? 'Unknown User'),

// Display role with default
Text(user.role?.displayName ?? 'No Role'),
```

---

## 2️⃣0️⃣ FORMAT RUPIAH

```dart
// Import intl
import 'package:intl/intl.dart';

// Format
String formatted = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
).format(15000000);

// Output: Rp 15.000.000
```

---

## 🎯 COMMON PATTERNS

### Pattern 1: Async Operation dengan Loading
```dart
ElevatedButton(
  onPressed: () async {
    setState(() => isLoading = true);
    try {
      // Do something
    } catch (e) {
      // Handle error
    } finally {
      setState(() => isLoading = false);
    }
  },
  child: isLoading ? Loading() : Text('Action'),
)
```

### Pattern 2: Safe Navigation
```dart
try {
  context.push('/valid-route');
} catch (e) {
  print('Navigation error: $e');
}
```

### Pattern 3: Error Handling
```dart
result.fold(
  (failure) => ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(failure.message)),
  ),
  (success) => print('Success: $success'),
);
```

### Pattern 4: State Verification
```dart
if (state case AuthAuthenticated(:final user) when user.role.isManagement) {
  // Admin-only content
}
```

---

## 🚨 COMMON ERRORS & FIXES

### Error: No MaterialScaffold found
**Fix:** Wrap dengan Scaffold()

### Error: BLoC not found
**Fix:** Add to MultiBlocProvider di main.dart

### Error: State is null
**Fix:** Check state type before accessing properties
```dart
if (state is AuthAuthenticated) {
  print(state.user.fullName); // Safe now
}
```

### Error: Route not found
**Fix:** Check route name di route_names.dart

### Error: Token not in header
**Fix:** Verify token saved & interceptor added

---

## ✨ PRO TIPS

1. **Use BlocListener untuk side effects** (navigation, snackbar)
2. **Use BlocBuilder untuk UI updates** (rebuild only)
3. **Always null-check** sebelum akses object properties
4. **Use const** untuk performance
5. **Prefer extension methods** untuk reusable logic
6. **Use named parameters** untuk clarity
7. **Comment untuk WHY** bukan WHAT
8. **Test Happy Path dulu** sebelum edge cases

---

**Copy-paste ready! Happy coding! 🚀**
