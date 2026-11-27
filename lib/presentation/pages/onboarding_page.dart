import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import 'login_page.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000));
    _fadeAnim = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const LoginPage(),
        transitionsBuilder: (_, anim, __, child) => SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width > 600;

    return GestureDetector(
      // Swipe kiri = langsung ke login
      onHorizontalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) < -150) _goToLogin();
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            // ── Blob dekorasi latar ──
            Positioned(
              top: -size.height * 0.12,
              right: -size.width * 0.18,
              child: _Blob(size: size.width * 0.72, color: AppColors.peach.withAlpha(130)),
            ),
            Positioned(
              bottom: size.height * 0.08,
              left: -size.width * 0.12,
              child: _Blob(size: size.width * 0.52, color: AppColors.peach.withAlpha(90)),
            ),
            Positioned(
              bottom: -size.height * 0.06,
              right: size.width * 0.05,
              child: _Blob(size: size.width * 0.38, color: AppColors.peachDark.withAlpha(80)),
            ),

            // ── Konten utama ──
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isWide ? 440 : double.infinity,
                  ),
                  child: FadeTransition(
                    opacity: _fadeAnim,
                    child: SlideTransition(
                      position: _slideAnim,
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(height: size.height * 0.055),

                              // ── Logo ──
                              Stack(
                                alignment: Alignment.center,
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                    width: 108,
                                    height: 108,
                                    decoration: BoxDecoration(
                                      color: AppColors.peach.withAlpha(100),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Container(
                                    width: 86,
                                    height: 86,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.peach.withAlpha(100),
                                          blurRadius: 24,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.dry_cleaning_rounded,
                                      size: 42,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const Positioned(
                                    top: -6,
                                    left: 0,
                                    child: _StarIcon(size: 16),
                                  ),
                                  const Positioned(
                                    bottom: -2,
                                    right: 2,
                                    child: _StarIcon(size: 11, color: AppColors.accent),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 20),

                              // ── Nama aplikasi ──
                              const Text(
                                'OutfitKu',
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.navy,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Your Style, Your Combination',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),

                              SizedBox(height: size.height * 0.038),

                              // ── Ilustrasi rak pakaian (CustomPaint) ──
                              Container(
                                height: 210,
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(170),
                                  borderRadius: BorderRadius.circular(28),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.peach.withAlpha(90),
                                      blurRadius: 28,
                                      offset: const Offset(0, 12),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(28),
                                  child: const CustomPaint(
                                    painter: _ClothesRackPainter(),
                                    child: SizedBox.expand(),
                                  ),
                                ),
                              ),

                              SizedBox(height: size.height * 0.038),

                              // ── Tagline ──
                              const Text(
                                'Temukan Padu Padan\nTerbaik untukmu',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Analisis warna pakaianmu dengan AI\ndan dapatkan rekomendasi cerdas.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  color: AppColors.textSecondary.withAlpha(200),
                                  height: 1.6,
                                ),
                              ),

                              SizedBox(height: size.height * 0.042),

                              // ── Tombol Mulai ──
                              GestureDetector(
                                onTap: _goToLogin,
                                child: Container(
                                  width: double.infinity,
                                  height: 54,
                                  decoration: BoxDecoration(
                                    color: AppColors.navy,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.navy.withAlpha(90),
                                        blurRadius: 18,
                                        offset: const Offset(0, 7),
                                      ),
                                    ],
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Mulai Sekarang',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward_rounded,
                                          color: Colors.white, size: 18),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 16),

                              // ── Sudah punya akun? ──
                              GestureDetector(
                                onTap: _goToLogin,
                                child: const Text.rich(
                                  TextSpan(
                                    text: 'Sudah punya akun? ',
                                    style: TextStyle(
                                        color: AppColors.textSecondary,
                                        fontSize: 13),
                                    children: [
                                      TextSpan(
                                        text: 'Masuk di sini',
                                        style: TextStyle(
                                          color: AppColors.navy,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 18),

                              // ── Swipe hint ──
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.swipe_left_rounded,
                                      color: AppColors.textMuted.withAlpha(160),
                                      size: 14),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Geser untuk lanjut',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted.withAlpha(160),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: size.height * 0.03),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Blob dekorasi ──
class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  const _Blob({required this.size, required this.color});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

// ── Sparkle / bintang ──
class _StarIcon extends StatelessWidget {
  final double size;
  final Color color;
  const _StarIcon({this.size = 14, this.color = AppColors.peachDark});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size(size, size),
        painter: _StarPainter(color: color),
      );
}

class _StarPainter extends CustomPainter {
  final Color color;
  const _StarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;
    final p = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2;
      canvas.drawLine(Offset(cx, cy),
          Offset(cx + r * math.cos(a), cy + r * math.sin(a)), p);
    }
    final p2 = Paint()
      ..color = color.withAlpha(140)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 2 + math.pi / 4;
      canvas.drawLine(Offset(cx, cy),
          Offset(cx + r * 0.6 * math.cos(a), cy + r * 0.6 * math.sin(a)), p2);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}

// ── Ilustrasi rak pakaian (CustomPainter) ──
class _ClothesRackPainter extends CustomPainter {
  const _ClothesRackPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background hangat
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFFFF8F3),
    );

    // ── Rel gantungan ──
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.06, 20, w * 0.88, 5),
        const Radius.circular(3),
      ),
      Paint()
        ..color = const Color(0xFF2D3748)
        ..style = PaintingStyle.fill,
    );

    // ── 3 item pakaian ──
    _drawJacket(canvas, w * 0.21, h);
    _drawShirt(canvas, w * 0.5, h);
    _drawPants(canvas, w * 0.79, h);
  }

  // Gantungan / hanger
  void _drawHanger(Canvas canvas, double cx, double railY) {
    final p = Paint()
      ..color = const Color(0xFF8B7355)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawLine(Offset(cx, railY + 4), Offset(cx, railY + 22), p);
    final path = Path()
      ..moveTo(cx, railY + 22)
      ..lineTo(cx - 34, railY + 46)
      ..moveTo(cx, railY + 22)
      ..lineTo(cx + 34, railY + 46);
    canvas.drawPath(path, p);
    canvas.drawLine(
        Offset(cx - 34, railY + 46), Offset(cx + 34, railY + 46), p);
  }

  // Jaket / blazer tan
  void _drawJacket(Canvas canvas, double cx, double h) {
    _drawHanger(canvas, cx, 20);
    const startY = 68.0;
    final endY = h - 22;
    const sw = 38.0;
    const bw = 30.0;

    final fill = Paint()
      ..color = const Color(0xFFE2B895)
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(cx - sw, startY)
      ..lineTo(cx - bw, endY)
      ..lineTo(cx + bw, endY)
      ..lineTo(cx + sw, startY)
      ..close();
    canvas.drawPath(bodyPath, fill);

    // Lapel kiri
    final lapel = Paint()
      ..color = const Color(0xFFCB9A74)
      ..style = PaintingStyle.fill;
    canvas.drawPath(
      Path()
        ..moveTo(cx - 9, startY)
        ..lineTo(cx - 2, startY + 26)
        ..lineTo(cx, startY + 18)
        ..close(),
      lapel,
    );
    // Lapel kanan
    canvas.drawPath(
      Path()
        ..moveTo(cx + 9, startY)
        ..lineTo(cx + 2, startY + 26)
        ..lineTo(cx, startY + 18)
        ..close(),
      lapel,
    );

    // Outline
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFFCB9A74)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Kantong kecil
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx + 11, startY + 44, 15, 10),
        const Radius.circular(2),
      ),
      Paint()
        ..color = const Color(0xFFCB9A74)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );
  }

  // Kemeja bergaris biru
  void _drawShirt(Canvas canvas, double cx, double h) {
    _drawHanger(canvas, cx, 20);
    const startY = 68.0;
    final endY = h - 24;
    const sw = 29.0;

    final fill = Paint()
      ..color = const Color(0xFFB8D4E8)
      ..style = PaintingStyle.fill;
    final bodyPath = Path()
      ..moveTo(cx - sw, startY)
      ..lineTo(cx - sw, endY - 5)
      ..quadraticBezierTo(cx - sw, endY, cx - sw + 7, endY)
      ..lineTo(cx + sw - 7, endY)
      ..quadraticBezierTo(cx + sw, endY, cx + sw, endY - 5)
      ..lineTo(cx + sw, startY)
      ..close();
    canvas.drawPath(bodyPath, fill);

    // Garis kemeja
    final stripe = Paint()
      ..color = Colors.white.withAlpha(110)
      ..strokeWidth = 1.4;
    for (var i = 0; i < 6; i++) {
      final y = startY + 12 + i * 13;
      canvas.drawLine(Offset(cx - sw + 3, y), Offset(cx + sw - 3, y), stripe);
    }

    // Outline
    canvas.drawPath(
      bodyPath,
      Paint()
        ..color = const Color(0xFF8BAEC5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Garis tengah (kancing)
    canvas.drawLine(
      Offset(cx, startY + 2),
      Offset(cx, endY - 6),
      Paint()
        ..color = const Color(0xFF8BAEC5)
        ..strokeWidth = 0.8,
    );

    // Kerah V
    final collar = Paint()
      ..color = const Color(0xFF8BAEC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(cx - 7, startY), Offset(cx, startY + 18), collar);
    canvas.drawLine(Offset(cx + 7, startY), Offset(cx, startY + 18), collar);
  }

  // Celana gelap
  void _drawPants(Canvas canvas, double cx, double h) {
    _drawHanger(canvas, cx, 20);
    const startY = 68.0;
    final midY = startY + (h - 18 - startY) * 0.38;
    final endY = h - 14;
    const hw = 27.0;

    final dark = Paint()
      ..color = const Color(0xFF374151)
      ..style = PaintingStyle.fill;

    // Pinggang
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(cx - hw, startY, hw * 2, 15),
        const Radius.circular(3),
      ),
      Paint()
        ..color = const Color(0xFF2D3748)
        ..style = PaintingStyle.fill,
    );

    // Kaki kiri
    canvas.drawPath(
      Path()
        ..moveTo(cx - hw, startY + 11)
        ..lineTo(cx - hw - 4, endY)
        ..lineTo(cx - 2, endY)
        ..lineTo(cx, midY)
        ..close(),
      dark,
    );

    // Kaki kanan
    canvas.drawPath(
      Path()
        ..moveTo(cx + hw, startY + 11)
        ..lineTo(cx + hw + 4, endY)
        ..lineTo(cx + 2, endY)
        ..lineTo(cx, midY)
        ..close(),
      dark,
    );

    // Lipatan celana
    final crease = Paint()
      ..color = const Color(0xFF4B5563)
      ..strokeWidth = 0.9;
    canvas.drawLine(Offset(cx - hw * 0.5, midY + 8), Offset(cx - hw - 2, endY - 2), crease);
    canvas.drawLine(Offset(cx + hw * 0.5, midY + 8), Offset(cx + hw + 2, endY - 2), crease);
  }

  @override
  bool shouldRepaint(covariant CustomPainter _) => false;
}
