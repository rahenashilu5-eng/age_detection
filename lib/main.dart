import 'package:flutter/material.dart';
import 'constants/japandi_theme.dart';
import 'pages/splash_page.dart';

void main() {
  runApp(const AgeGenderApp());
}

class AgeGenderApp extends StatelessWidget {
  const AgeGenderApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Age & Gender Predictor',
      debugShowCheckedModeBanner: false,
      theme: JapandiTheme.theme,
      home: const SplashPage(),
    );
  }
}
