import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app/theme.dart';
import 'package:app/constants.dart';
import 'package:app/providers/index.dart';
import 'package:app/widgets/bottom_nav_bar.dart';

// Screens
import 'package:app/screens/splash_screen.dart';
import 'package:app/screens/onboarding_screen.dart';
import 'package:app/screens/signup_screen.dart';
import 'package:app/screens/signin_screen.dart';
import 'package:app/screens/home_screen.dart';
import 'package:app/screens/planner_screen.dart';
import 'package:app/screens/flashcards_screen.dart';
import 'package:app/screens/analytics_screen.dart';
import 'package:app/screens/profile_screen.dart';
import 'package:app/screens/ai_planner_screen.dart';
import 'package:app/screens/study_timer_screen.dart';
import 'package:app/screens/add_exam_screen.dart';
import 'package:app/screens/template_browser_screen.dart';
import 'package:app/screens/exam_detail_screen.dart';
import 'package:app/screens/subject_detail_screen.dart';
import 'package:app/screens/notifications_screen.dart';
import 'package:app/services/notification_service.dart';
import 'package:app/screens/manual_add_exam_screen.dart';
import 'package:app/screens/flashcard_review_screen.dart';
import 'package:app/screens/forgot_password_screen.dart';
import 'package:app/screens/otp_verification_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  try {
    await NotificationService().initialize().timeout(const Duration(seconds: 3));
  } catch (e) {
    debugPrint('Notification initialization timed out or failed: $e');
  }

  runApp(
    MultiProvider(
      providers: AppProviders.providers,
      child: const StudyTrackerApp(),
    ),
  );
}

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final GoRouter _router = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    // Full-screen routes
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/signin',
      builder: (context, state) => const SigninScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: '/verify-otp',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return OtpVerificationScreen(email: extra?['email'] ?? '');
      },
    ),
    
    // Immersive routes (no bottom nav)
    GoRoute(
      path: '/ai-plan',
      builder: (context, state) => const AiPlannerScreen(),
    ),
    GoRoute(
      path: '/flashcards/review',
      builder: (context, state) => const FlashcardReviewScreen(),
    ),
    GoRoute(
      path: '/study-timer',
      builder: (context, state) {
        return StudyTimerScreen(
          extra: state.extra as Map<String, dynamic>?,
        );
      },
    ),
    GoRoute(
      path: '/add-exam',
      builder: (context, state) => const AddExamScreen(),
    ),
    GoRoute(
      path: '/manual-add-exam',
      builder: (context, state) => const ManualAddExamScreen(),
    ),
    GoRoute(
      path: '/exam/:examId',
      builder: (context, state) => ExamDetailScreen(
        examId: state.pathParameters['examId']!,
      ),
    ),
    GoRoute(
      path: '/exam/:examId/subject/:subjectId',
      builder: (context, state) => SubjectDetailScreen(
        examId: state.pathParameters['examId']!,
        subjectId: state.pathParameters['subjectId']!,
      ),
    ),
    GoRoute(
      path: '/templates',
      builder: (context, state) => const TemplateBrowserScreen(),
    ),
    GoRoute(
      path: '/notifications',
      builder: (context, state) => const NotificationsScreen(),
    ),

    // Shell Route (Persistent Bottom Nav)
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return MainScaffold(child: child);
      },
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/planner',
          builder: (context, state) => const PlannerScreen(),
        ),
        GoRoute(
          path: '/flashcards',
          builder: (context, state) => const FlashcardsScreen(),
        ),
        GoRoute(
          path: '/analytics',
          builder: (context, state) => const AnalyticsScreen(),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) => const ProfileScreen(),
        ),
      ],
    ),
  ],
);

class StudyTrackerApp extends StatelessWidget {
  const StudyTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'StudyTracker',
      theme: AppTheme.darkTheme,
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
