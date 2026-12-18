import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'pages/login_page.dart';
import 'pages/home_page.dart';
import 'pages/register_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pages/verification_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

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
  '/verification': (context) {
  final email = ModalRoute.of(context)!.settings.arguments as String;

  return VerificationPage(email: email);
},
},
    );
  }
}
