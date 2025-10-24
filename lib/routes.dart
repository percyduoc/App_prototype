import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/publish_job_screen.dart';
import 'screens/jobs_list_screen.dart';
import 'screens/applicants_list_screen.dart';
import 'screens/history_screen.dart';
import 'screens/admin_screen.dart';


class RouteGenerator {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => LoginScreen());
      case '/home':
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(builder: (_) => HomeScreen(role: args?['role'] ?? 'trabajador'));
      case '/publish':
        return MaterialPageRoute(builder: (_) => PublishJobScreen());
      case '/jobs':
        return MaterialPageRoute(builder: (_) => JobsListScreen());
      case '/applicants':
        final jobId = settings.arguments as int?;
        return MaterialPageRoute(builder: (_) => ApplicantsListScreen(jobId: jobId ?? 0));
      case '/history':
        return MaterialPageRoute(builder: (_) => HistoryScreen());
      case '/admin':
        return MaterialPageRoute(builder: (_) => AdminScreen());
      default:
        return MaterialPageRoute(builder: (_) => Scaffold(body: Center(child: Text('Ruta no encontrada'))));
    }
  }
}