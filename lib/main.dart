
import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'pages/home/welcome_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DoNowApp());
}

class DoNowApp extends StatelessWidget {
  const DoNowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DoNow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const WelcomePage(),
    );
  }
}
