import 'package:flutter/material.dart';
import 'dart:math' as math;

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}

// ── Colors ────────────────────────────────────────────────────────────────────
const kDarkRed = Color(0xFF8B0000);
const kLightRed = Color(0xFFB71C1C);
const kCardBg = Color(0xFFF2E8E8);

// =============================================================================
//  SPLASH SCREEN
// =============================================================================
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _zoomCtrl;
  late final Animation<double> _zoomAnim;

  late final AnimationController _cardCtrl;
  late final Animation<double> _cardAnim;

  bool _cardVisible = false;

  @override
  void initState() {
    super.initState();

    _zoomCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _zoomAnim = CurvedAnimation(parent: _zoomCtrl, curve: Curves.easeInOut);

    _cardCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _cardAnim = CurvedAnimation(parent: _cardCtrl, curve: Curves.easeOut);

    _runSequence();
  }

  Future<void> _runSequence() async {
    await Future.delayed(const Duration(milliseconds: 900));
    await _zoomCtrl.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    setState(() => _cardVisible = true);
    _cardCtrl.forward();
  }

  @override
  void dispose() {
    _zoomCtrl.dispose();
    _cardCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: kDarkRed,
      body: AnimatedBuilder(
        animation: Listenable.merge([_zoomAnim, _cardAnim]),
        builder: (ctx, _) {
          final t = _zoomAnim.value;
          final cardY = size.height * 0.45 * (1 - _cardAnim.value);

          return Stack(
            fit: StackFit.expand,
            children: [
              const ColoredBox(color: kDarkRed),

              ClipPath(
                clipper: _RectToCornerClipper(
                  progress: t,
                  screenSize: size,
                  rectBottomFraction: 0.55,
                ),
                child: const ColoredBox(color: kLightRed),
              ),
              if (_cardVisible)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  top: size.height * 0.38 + cardY,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(28),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RectToCornerClipper extends CustomClipper<Path> {
  final double progress;
  final Size screenSize;
  final double rectBottomFraction;

  const _RectToCornerClipper({
    required this.progress,
    required this.screenSize,
    required this.rectBottomFraction,
  });

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  Path getClip(Size s) {
    final t = Curves.easeInOut.transform(progress);

    // -------------------------
    // START = bottom curve shape
    final startBottom = s.height * 0.85;

    // END = big circle on right
    final endRadius = s.width * 0.85;
    final endCx = s.width + endRadius * 0.15;
    final endCy = s.height * 0.15;

    if (progress < 0.02) {
      // pure bottom curve at beginning
      final path = Path();
      path.lineTo(0, startBottom);
      path.quadraticBezierTo(s.width / 2, s.height, s.width, startBottom);
      path.lineTo(s.width, 0);
      path.close();
      return path;
    }

    // Animate into circle
    final left = _lerp(0, endCx - endRadius, t);
    final top = _lerp(0, endCy - endRadius, t);
    final right = _lerp(s.width, endCx + endRadius, t);
    final bottom = _lerp(startBottom, endCy + endRadius, t);

    final width = right - left;
    final height = bottom - top;

    final radius = _lerp(0, endRadius, t);

    if (progress > 0.95) {
      return Path()..addOval(
        Rect.fromCircle(center: Offset(endCx, endCy), radius: endRadius),
      );
    }

    return Path()..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTRB(left, top, right, bottom),
        Radius.circular(radius.clamp(0, endRadius)),
      ),
    );
  }

  @override
  bool shouldReclip(covariant _RectToCornerClipper oldClipper) =>
      oldClipper.progress != progress;
}
