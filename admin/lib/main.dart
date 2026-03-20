import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'theme.dart';
import 'constants.dart';
import 'providers/admin_auth_provider.dart';
import 'providers/dashboard_provider.dart';
import 'providers/admin_provider.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/templates_screen.dart';
import 'screens/create_template_screen.dart';
import 'screens/users_screen.dart';
import 'screens/analytics_screen.dart';
import 'screens/announcements_screen.dart';
import 'screens/settings_screen.dart';
import 'widgets/admin_sidebar.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AdminAuthProvider()),
        ChangeNotifierProvider(create: (_) => DashboardProvider()),
        ChangeNotifierProvider(create: (_) => AdminProvider()),
      ],
      child: const StudyTrackerAdminApp(),
    ),
  );
}

// ── NAVIGATION & GUARDS ──

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/login',
  redirect: (context, state) {
    final authProv = context.read<AdminAuthProvider>();
    final loggingIn = state.matchedLocation == '/login';

    if (!authProv.isLoggedIn && !loggingIn) return '/login';
    if (authProv.isLoggedIn && loggingIn) return '/dashboard';
    
    // Check admin status
    if (authProv.isLoggedIn && authProv.adminProfile != null && !authProv.adminProfile!.isAdmin) {
      authProv.signOut();
      return '/login?error=access_denied';
    }
    
    return null;
  },
  routes: [
    GoRoute(
      path: '/login',
      builder: (context, state) => const AdminLoginScreen(),
    ),
    ShellRoute(
      builder: (context, state, child) => AdminShell(child: child),
      routes: [
        GoRoute(
          path: '/dashboard',
          builder: (context, state) => const DashboardScreen(),
        ),
        GoRoute(
          path: '/templates',
          builder: (context, state) => const TemplatesScreen(),
          routes: [
            GoRoute(
              path: 'new',
              builder: (context, state) => const CreateTemplateScreen(),
            ),
          ],
        ),
        GoRoute(
          path: '/users',
          builder: (context, state) => const UsersScreen(),
        ),
        GoRoute(
          path: '/analytics',
          builder: (context, state) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: '/announcements',
          builder: (context, state) => const AnnouncementsScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
  ],
);

class StudyTrackerAdminApp extends StatelessWidget {
  const StudyTrackerAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyTracker Admin',
      theme: AppTheme.darkTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}

class AdminShell extends StatelessWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Row(
        children: [
          const AdminSidebar(),
          Expanded(
            child: Container(
              color: AppTheme.background,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
