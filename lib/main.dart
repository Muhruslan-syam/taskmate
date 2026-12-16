import 'package:flutter/material.dart';

import 'theme/app_theme.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/register_page.dart';

void main() {
  runApp(const TaskMateApp());
}

class TaskMateApp extends StatelessWidget {
  const TaskMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskMate',
      theme: AppTheme.theme,
      initialRoute: '/',
     routes: {
  '/': (context) => const LoginPage(),
  '/home': (context) => const HomePage(),
  '/register': (context) => const RegisterPage(),
},
    );
  }
}
