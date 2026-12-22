import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthCheckScreen extends StatefulWidget {
  const AuthCheckScreen({super.key});

  @override
  State<AuthCheckScreen> createState() => _AuthCheckScreenState();
}

class _AuthCheckScreenState extends State<AuthCheckScreen>
    with TickerProviderStateMixin {
  final AuthService _authService = AuthService();

  late final AnimationController _introController;
  late final AnimationController _ambientController;

  bool _isChecking = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();

    _checkAuthentication();
  }

  Future<void> _checkAuthentication() async {
    if (!mounted) return;

    setState(() {
      _isChecking = true;
      _hasError = false;
    });

    try {
      final validationFuture = _authService.validateToken();

      if (!_introController.isCompleted) {
        await _introController.forward();
      }

      final isValid = await validationFuture;

      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 900),
          pageBuilder: (_, animation, secondaryAnimation) {
            return isValid ? const HomePage() : const LoginScreen();
          },
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isChecking = false;
        _hasError = true;
      });
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final logoAnimation = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.25, 0.75, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: const Color(0xFF06150E),
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(painter: StaticCinematicBackgroundPainter()),
          ),
          RepaintBoundary(
            child: AnimatedBuilder(
              animation: _ambientController,
              builder: (context, child) {
                return CustomPaint(
                  painter: DynamicCinematicBackgroundPainter(
                    phase: _ambientController.value,
                  ),
                );
              },
            ),
          ),
          Center(
            child: FadeTransition(
              opacity: logoAnimation,
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.65,
                  end: 1,
                ).animate(logoAnimation),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildLogo(),
                    const SizedBox(height: 20),
                    const Text(
                      'SCANEZ. COMPRENEZ. COMPAREZ. ÉCONOMISEZ.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFFB8D5C2),
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 2.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 45,
            right: 45,
            bottom: 95,
            child: FadeTransition(
              opacity: CurvedAnimation(
                parent: _introController,
                curve: const Interval(0.55, 0.9),
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: 130,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: _hasError ? _introController.value : null,
                        minHeight: 2,
                        backgroundColor: Colors.white12,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color(0xFF65C58B),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 17),
                  Text(
                    _hasError
                        ? 'UNABLE TO CONNECT'
                        : 'PREPARING YOUR EXPERIENCE',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 10,
                      letterSpacing: 2,
                    ),
                  ),
                  if (_hasError) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _checkAuthentication,
                      child: const Text(
                        'RETRY',
                        style: TextStyle(
                          color: Color(0xFF8BD9A8),
                          letterSpacing: 2,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(Icons.qr_code_scanner, color: Color(0xFF75D99B), size: 48),
        const SizedBox(width: 12),
        RichText(
          text: const TextSpan(
            children: [
              TextSpan(
                text: 'SCAN',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              TextSpan(
                text: 'FOOD',
                style: TextStyle(
                  color: Color(0xFF75D99B),
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
              TextSpan(
                text: ' TN',
                style: TextStyle(
                  color: Color(0xFFFFA34D),
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class StaticCinematicBackgroundPainter extends CustomPainter {
  StaticCinematicBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final backgroundPaint =
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF06150E), Color(0xFF103D27), Color(0xFF071A12)],
          ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    _drawNoise(canvas, size);
    _drawVignette(canvas, size);
  }

  void _drawNoise(Canvas canvas, Size size) {
    final random = math.Random(42);
    final noisePaint = Paint();

    for (int i = 0; i < 400; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final opacity = 0.018 + random.nextDouble() * 0.035;

      noisePaint.color = Colors.white.withValues(alpha: opacity);

      canvas.drawRect(Rect.fromLTWH(x, y, 1, 1), noisePaint);
    }
  }

  void _drawVignette(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.transparent,
              Colors.transparent,
              Colors.black.withValues(alpha: 0.55),
            ],
            stops: const [0.25, 0.58, 1],
          ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, paint);
  }

  @override
  bool shouldRepaint(covariant StaticCinematicBackgroundPainter oldDelegate) {
    return false;
  }
}

class DynamicCinematicBackgroundPainter extends CustomPainter {
  final double phase;

  DynamicCinematicBackgroundPainter({required this.phase});

  @override
  void paint(Canvas canvas, Size size) {
    _drawGlow(canvas, size);
    _drawLightStreaks(canvas, size);
  }

  void _drawGlow(Canvas canvas, Size size) {
    final pulse = (math.sin(phase * math.pi * 2) + 1) / 2;

    final center = Offset(size.width * 0.5, size.height * 0.46);

    final color =
        Color.lerp(
          const Color(0xFF35A966),
          const Color(0xFFFF963D),
          pulse * 0.2,
        )!;

    final paint =
        Paint()
          ..shader = RadialGradient(
            colors: [
              color.withValues(alpha: 0.08 + pulse * 0.07),
              const Color(0xFF35A966).withValues(alpha: 0.025),
              Colors.transparent,
            ],
          ).createShader(
            Rect.fromCircle(center: center, radius: size.width * 0.7),
          );

    canvas.drawRect(Offset.zero & size, paint);
  }

  void _drawLightStreaks(Canvas canvas, Size size) {
    final glowPaint =
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 8
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);

    final sharpPaint =
        Paint()
          ..strokeCap = StrokeCap.round
          ..strokeWidth = 1;

    for (int i = 0; i < 7; i++) {
      final offset = i / 7;
      final movement = (phase * 1.5 + offset) % 1.4;

      final x = size.width * (movement - 0.2);
      final y = size.height * (0.18 + i * 0.095);

      final wave = math.sin(phase * math.pi * 2 + i) * 12;

      final color =
          i % 3 == 0 ? const Color(0xFFFF963D) : const Color(0xFF4DDB88);

      final start = Offset(x - 90, y + 25 + wave);
      final end = Offset(x + 100, y - 25 + wave);

      glowPaint.color = color.withValues(alpha: 0.10);
      canvas.drawLine(start, end, glowPaint);

      sharpPaint.color = color.withValues(alpha: 0.28);
      canvas.drawLine(start, end, sharpPaint);
    }
  }

  @override
  bool shouldRepaint(covariant DynamicCinematicBackgroundPainter oldDelegate) {
    return oldDelegate.phase != phase;
  }
}
