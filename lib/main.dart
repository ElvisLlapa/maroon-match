import 'package:flutter/material.dart';
import 'screens/welcome_screen.dart';

void main() {
  runApp(const MaroonMatchApp());
}

class MaroonMatchApp extends StatelessWidget {
  const MaroonMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Maroon Match',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF800020),
        ),
        useMaterial3: true,
      ),
      home: const WelcomeScreen(),
    );
  }
}