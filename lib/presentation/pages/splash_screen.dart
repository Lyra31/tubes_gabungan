import 'package:flutter/material.dart';
import 'login_page.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  static const Color cream = Color(0xFFF0DDC8);
  static const Color brown = Color(0xFF79513C);
  static const Color darkBrown = Color(0xFF513A2C);

  // Foto pasangan cewek & cowok (bisa diganti link foto pilihanmu)
  static const String coupleModelUrl =
      'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSfK9jyFdHrk3ARFi3chnczsHOmeu7gdLiEYEwhFoIEvP1pCTPXxENiVho1&s=10';
  static const String outerUrl =
      'https://images.unsplash.com/photo-1591047139829-d91aecb6caea?auto=format&fit=crop&w=700&q=80';
  static const String bagUrl =
      'https://images.unsplash.com/photo-1584917865442-de89df76afd3?auto=format&fit=crop&w=600&q=80';
  static const String glassesUrl =
      'https://images.unsplash.com/photo-1572635196237-14b3f281503f?auto=format&fit=crop&w=600&q=80';
  static const String shoesUrl =
      'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?auto=format&fit=crop&w=600&q=80';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // Tetap dalam frame mobile agar tidak melebar seperti web
            constraints: const BoxConstraints(maxWidth: 430),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 6),

                  // JUDUL
                  LayoutBuilder(
                    builder: (context, titleBox) {
                      final titleSize =
                          (titleBox.maxWidth * 0.115).clamp(34.0, 46.0);

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              Text(
                                'Effortless',
                                style: TextStyle(
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.8,
                                  height: 1.05,
                                  foreground: Paint()
                                    ..style = PaintingStyle.stroke
                                    ..strokeWidth = 3
                                    ..color = Colors.white.withOpacity(0.9),
                                ),
                              ),
                              Text(
                                'Effortless',
                                style: TextStyle(
                                  fontSize: titleSize,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -1.8,
                                  height: 1.05,
                                  color: const Color(0xFFA27F6B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Wardrobe',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: brown,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Streamline your outfit decisions,\n'
                    'reducing fatigue while maximizing\n'
                    'your closet potential.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.5,
                      color: Color(0xFF806B5C),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // KOLASE MOBILE (Model cewek & cowok + item fashion)
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, box) {
                        final w = box.maxWidth;
                        final h = box.maxHeight;

                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            // Aksen lingkaran lembut di belakang
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _MobileDecorPainter(),
                              ),
                            ),

                            // Foto utama model cewek & cowok berdua (sisi kanan atas/tengah)
                            Positioned(
                              right: 0,
                              top: h * 0.02,
                              width: w * 0.62,
                              height: h * 0.72,
                              child: _FashionPhotoCard(
                                imageUrl: coupleModelUrl,
                                borderRadius: 24,
                                fallbackIcon: Icons.people,
                                iconColor: const Color(0xFFB99A7D),
                              ),
                            ),

                            // Kacamata hitam (kiri atas)
                            Positioned(
                              left: w * 0.03,
                              top: h * 0.05,
                              width: w * 0.28,
                              height: h * 0.13,
                              child: _FashionPhotoCard(
                                imageUrl: glassesUrl,
                                borderRadius: 16,
                                fallbackIcon: Icons.visibility,
                                iconColor: darkBrown,
                              ),
                            ),

                            // Outer / jacket (kiri tengah)
                            Positioned(
                              left: 0,
                              top: h * 0.22,
                              width: w * 0.35,
                              height: h * 0.34,
                              child: _FashionPhotoCard(
                                imageUrl: outerUrl,
                                borderRadius: 20,
                                fallbackIcon: Icons.checkroom,
                                iconColor: brown,
                              ),
                            ),

                            // Tas (kiri bawah)
                            Positioned(
                              left: w * 0.04,
                              bottom: h * 0.05,
                              width: w * 0.26,
                              height: h * 0.17,
                              child: _FashionPhotoCard(
                                imageUrl: bagUrl,
                                borderRadius: 18,
                                fallbackIcon: Icons.shopping_bag_outlined,
                                iconColor: brown,
                              ),
                            ),

                            // Sepatu (kanan bawah, menyandingi foto pasangan)
                            Positioned(
                              right: w * 0.04,
                              bottom: h * 0.04,
                              width: w * 0.54,
                              height: h * 0.20,
                              child: _FashionPhotoCard(
                                imageUrl: shoesUrl,
                                borderRadius: 18,
                                fallbackIcon: Icons.directions_walk,
                                iconColor: darkBrown,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  // TOMBOL GET STARTED
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginPage(),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F1B18),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Get Started',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          SizedBox(width: 8),
                          Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FashionPhotoCard extends StatelessWidget {
  final String imageUrl;
  final double borderRadius;
  final IconData fallbackIcon;
  final Color iconColor;

  const _FashionPhotoCard({
    required this.imageUrl,
    required this.borderRadius,
    required this.fallbackIcon,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF9EFE4),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withOpacity(0.9),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF513A2C).withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF79513C),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => Center(
          child: Icon(
            fallbackIcon,
            size: 34,
            color: iconColor,
          ),
        ),
      ),
    );
  }
}

class _MobileDecorPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final circlePaint = Paint()
      ..color = const Color(0xFFE4CCB2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      Offset(size.width * 0.22, size.height * 0.42),
      size.width * 0.24,
      circlePaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.45),
      size.width * 0.30,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
