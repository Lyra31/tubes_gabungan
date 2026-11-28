import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _bgCream = Color(0xFFFAF0E6);
  static const Color _navy = Color(0xFF183456);
  static const Color _mutedNavy = Color(0xFF3A4B61);
  static const Color _sparkleColor = Color(0xFFE5987E);

  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  bool _navigated = false;

  void _goToLogin() {
    if (!mounted || _navigated) return;
    _navigated = true;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (_, __, ___) => const LoginPage(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.05),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic));

    _ctrl.forward();

    // Otomatis masuk ke LoginPage setelah 20 menit (atau tap layar untuk langsung lanjut)
    Future.delayed(const Duration(minutes: 20), _goToLogin);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: GestureDetector(
        onTap: _goToLogin,
        behavior: HitTestBehavior.opaque,
        child: Scaffold(
        backgroundColor: _bgCream,
        body: Stack(
          children: [
            // Layer 1: Latar Belakang Gelombang Organik
            Positioned.fill(
              child: CustomPaint(
                painter: _SplashWavePainter(),
              ),
            ),

            // Layer 2: Konten Utama
            SafeArea(
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: size.width > 520 ? 430 : double.infinity,
                      ),
                      child: Column(
                        children: [
                          const Spacer(flex: 2),

                          // Logo Hanger Garis + 2 Sparkles di kiri atas
                          SizedBox(
                            width: 170,
                            height: 82,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  top: 2,
                                  left: 6,
                                  child: CustomPaint(
                                    size: const Size(22, 22),
                                    painter: _SparklePainter(_sparkleColor),
                                  ),
                                ),
                                Positioned(
                                  top: 22,
                                  left: 24,
                                  child: CustomPaint(
                                    size: const Size(12, 12),
                                    painter: _SparklePainter(_sparkleColor),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: CustomPaint(
                                    size: const Size(118, 58),
                                    painter: _HangerPainter(_navy),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 14),

                          // Judul Brand
                          const Text(
                            'OutfitKu',
                            style: TextStyle(
                              fontSize: 42,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: _navy,
                              height: 1.08,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Your Style, Your Combination',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.2,
                              color: _mutedNavy,
                            ),
                          ),

                          const Spacer(flex: 1),

                          // Ilustrasi Rak Pakaian Realistis (tanpa card/kotak)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxHeight: size.height * 0.36,
                              ),
                              child: Image.asset(
                                'assets/images/outfitku_clothing_rack.png',
                                width: size.width * 0.88,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // 1. Wave Blob Kanan Atas (Soft Pink-Peach Cerah)
    final topPaint = Paint()
      ..color = const Color(0xFFFCD9CC).withAlpha(205)
      ..style = PaintingStyle.fill;
    final topPath = Path()
      ..moveTo(w * 0.42, 0)
      ..cubicTo(w * 0.48, h * 0.08, w * 0.62, h * 0.06, w * 0.72, h * 0.14)
      ..cubicTo(w * 0.82, h * 0.22, w * 0.90, h * 0.19, w, h * 0.25)
      ..lineTo(w, 0)
      ..close();
    canvas.drawPath(topPath, topPaint);

    // 2. Wave Blob Bawah Lapisan 1
    final bot1Paint = Paint()
      ..color = const Color(0xFFFFEAE2).withAlpha(235)
      ..style = PaintingStyle.fill;
    final bot1Path = Path()
      ..moveTo(0, h * 0.76)
      ..cubicTo(w * 0.28, h * 0.71, w * 0.56, h * 0.83, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(bot1Path, bot1Paint);

    // 3. Wave Blob Bawah Lapisan 2
    final bot2Paint = Paint()
      ..color = const Color(0xFFF8CFC0).withAlpha(165)
      ..style = PaintingStyle.fill;
    final bot2Path = Path()
      ..moveTo(0, h * 0.84)
      ..cubicTo(w * 0.34, h * 0.91, w * 0.68, h * 0.78, w, h * 0.86)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(bot2Path, bot2Paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HangerPainter extends CustomPainter {
  final Color color;
  _HangerPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Kait gantungan atas (hook)
    final hookPath = Path()
      ..moveTo(w * 0.45, h * 0.24)
      ..cubicTo(w * 0.45, h * 0.04, w * 0.58, h * 0.04, w * 0.58, h * 0.20)
      ..cubicTo(w * 0.58, h * 0.30, w * 0.50, h * 0.32, w * 0.50, h * 0.40);
    canvas.drawPath(hookPath, paint);

    // Segitiga badan gantungan
    final bodyPath = Path()
      ..moveTo(w * 0.50, h * 0.40)
      ..lineTo(w * 0.08, h * 0.82)
      ..quadraticBezierTo(w * 0.03, h * 0.88, w * 0.10, h * 0.90)
      ..lineTo(w * 0.90, h * 0.90)
      ..quadraticBezierTo(w * 0.97, h * 0.88, w * 0.92, h * 0.82)
      ..close();
    canvas.drawPath(bodyPath, paint);
  }

  @override
  bool shouldRepaint(covariant _HangerPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _SparklePainter extends CustomPainter {
  final Color color;
  _SparklePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    final cy = h / 2;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(cx, 0)
      ..quadraticBezierTo(cx, cy, w, cy)
      ..quadraticBezierTo(cx, cy, cx, h)
      ..quadraticBezierTo(cx, cy, 0, cy)
      ..quadraticBezierTo(cx, cy, cx, 0)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SparklePainter oldDelegate) =>
      oldDelegate.color != color;
}
