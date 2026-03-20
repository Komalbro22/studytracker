import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import 'auth_provider.dart';
import 'exam_provider.dart';
import 'plan_provider.dart';
import 'session_provider.dart';
import 'flashcard_provider.dart';
import 'analytics_provider.dart';
import 'template_provider.dart';
import 'notification_provider.dart';

class AppProviders {
  static List<SingleChildWidget> providers = [
    ChangeNotifierProvider(create: (_) => AuthProvider()),
    ChangeNotifierProvider(create: (_) => ExamProvider()),
    ChangeNotifierProvider(create: (_) => PlanProvider()),
    ChangeNotifierProvider(create: (_) => SessionProvider()),
    ChangeNotifierProvider(create: (_) => FlashcardProvider()),
    ChangeNotifierProvider(create: (_) => AnalyticsProvider()),
    ChangeNotifierProvider(create: (_) => TemplateProvider()),
    ChangeNotifierProvider(create: (_) => NotificationProvider()),
  ];
}
