import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Bonjour ! 👋',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.w900,
            letterSpacing: -1.1,
            color: Color(0xFF26372D),
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Prêt à faire de meilleurs choix aujourd’hui ?',
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
