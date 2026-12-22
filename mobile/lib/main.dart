import 'package:flutter/material.dart';

import 'screens/auth_check_screen.dart';

void main() {
  runApp(const ScanFoodApp());
}

class ScanFoodApp extends StatelessWidget {
  const ScanFoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ScanFood TN',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF8F7F1),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF176B45)),
        fontFamily: 'Roboto',
      ),
      home: const AuthCheckScreen(),
    );
  }
}
