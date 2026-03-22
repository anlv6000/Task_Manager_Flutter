import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/task_comment_screen.dart';
import 'screens/task_attachment_screen.dart';
import 'screens/task_logwork_screen.dart';
import 'screens/task_status_screen.dart';
import 'screens/task_assign_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/notification_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Project Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey[100],
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
          elevation: 2,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 3,
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
      home: const SplashScreen(),
      routes: {
        '/home': (context) => const HomeScreen(role: 'user'),
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/notifications': (context) => const NotificationScreen(),
        '/task_comment': (context) {
          final taskId = ModalRoute.of(context)!.settings.arguments as String;
          return TaskCommentScreen(taskId: taskId);
        },
        '/task_attachment': (context) {
          final taskId = ModalRoute.of(context)!.settings.arguments as String;
          return TaskAttachmentScreen(taskId: taskId);
        },
        '/task_logwork': (context) {
          final taskId = ModalRoute.of(context)!.settings.arguments as String;
          return TaskLogWorkScreen(taskId: taskId);
        },
        '/task_status': (context) {
          final taskId = ModalRoute.of(context)!.settings.arguments as String;
          return TaskStatusScreen(taskId: taskId);
        },
        '/task_assign': (context) {
          final taskId = ModalRoute.of(context)!.settings.arguments as String;
          return TaskAssignScreen(taskId: taskId);
        },
      },
    );
  }
}
