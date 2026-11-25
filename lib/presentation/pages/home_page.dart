import 'package:flutter/material.dart';
import '../../data/models/wardrobe_models.dart';
import 'scan_type_page.dart';

class HomePage extends StatelessWidget {
  final void Function(int) onSwitchTab;
  final void Function(OutfitHistory) onAddHistory;
  final void Function(FavoriteItem) onAddFavorite;
  final void Function(int) onRemoveFavorite;
  final List<FavoriteItem> favorites;

  const HomePage({
    super.key,
    required this.onSwitchTab,
    required this.onAddHistory,
    required this.onAddFavorite,
    required this.onRemoveFavorite,
    required this.favorites,
  });

  static const Color navy = Color(0xFF183456);
  static const Color cream = Color(0xFFFFF6EF);
  static const Color peach = Color(0xFFFFC39F);
  static const Color muted = Color(0xFF68758A);

  bool _isFavorite(int productId) =>
      favorites.any((f) => f.productId == productId);

  void _toggleFavorite(FavoriteItem item, bool add) {
    if (add) {
      onAddFavorite(item);
    } else {
      onRemoveFavorite(item.productId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: cream,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(
              painter: OutfitBackgroundPainter(),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final desktop = constraints.maxWidth >= 900;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: desktop ? 35 : 20,
                    vertical: desktop ? 25 : 18,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1400),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeader(desktop),
                          SizedBox(height: desktop ? 30 : 22),
                          if (desktop)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: _buildMainContent(context, true),
                                ),
                                const SizedBox(width: 25),
                                Expanded(
                                  flex: 3,
                                  child: _buildSidebar(context),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                _buildMainContent(context, false),
                                const SizedBox(height: 22),
                                _buildSidebar(context),
                              ],
                            ),
                          const SizedBox(height: 30),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // HEADER

  Widget _buildHeader(bool desktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.checkroom_outlined,
              color: navy,
              size: 43,
            ),
            const SizedBox(width: 12),
            const Text(
              'OutfitKu',
              style: TextStyle(
                color: navy,
                fontSize: 30,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Spacer(),
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_rounded,
                color: navy,
                size: 25,
              ),
            ),
          ],
        ),
        SizedBox(height: desktop ? 40 : 25),
        Text(
          'Halo, Fashionista! 👋',
          style: TextStyle(
            fontSize: desktop ? 42 : 25,
            fontWeight: FontWeight.w800,
            color: navy,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Temukan padu padan terbaik\nuntuk gaya kamu!',
          style: TextStyle(
            fontSize: desktop ? 22 : 15,
            height: 1.5,
            color: muted,
          ),
        ),
      ],
    );
  }

  // MAIN CONTENT

  Widget _buildMainContent(BuildContext context, bool desktop) {
    return Column(
      children: [
        _buildScanBanner(context, desktop),
        const SizedBox(height: 25),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: desktop ? 2.3 : 1.35,
          children: [
            _buildMenuCard(
              icon: Icons.favorite_rounded,
              iconColor: const Color(0xFFFF786A),
              label: 'Favorit',
              subtitle: 'Lihat koleksi favoritmu',
              horizontal: desktop,
              onTap: () => onSwitchTab(1),
            ),
            _buildMenuCard(
              icon: Icons.access_time_rounded,
              iconColor: const Color(0xFFFFA05F),
              label: 'Riwayat',
              subtitle: 'Lihat riwayat analisis',
              horizontal: desktop,
              onTap: () => onSwitchTab(2),
            ),
            _buildMenuCard(
              icon: Icons.person_rounded,
              iconColor: const Color(0xFFFFA05F),
              label: 'Profil',
              subtitle: 'Kelola akunmu',
              horizontal: desktop,
              onTap: () => onSwitchTab(3),
            ),
            _buildMenuCard(
              icon: Icons.settings_rounded,
              iconColor: const Color(0xFFFFA05F),
              label: 'Pengaturan',
              subtitle: 'Atur aplikasi',
              horizontal: desktop,
              onTap: () => onSwitchTab(3),
            ),
          ],
        ),
      ],
    );
  }

  // SCAN BANNER

  Widget _buildScanBanner(BuildContext context, bool desktop) {
    return GestureDetector(
      onTap: () => _goScan(context),
      child: Container(
        height: desktop ? 160 : 130,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF183456),
              Color(0xFF29496F),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(27),
          boxShadow: [
            BoxShadow(
              color: navy.withValues(alpha: 0.18),
              blurRadius: 15,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              right: -15,
              bottom: -55,
              child: Icon(
                Icons.checkroom_rounded,
                size: desktop ? 200 : 150,
                color: Colors.white.withValues(alpha: 0.22),
              ),
            ),
            Positioned(
              right: 65,
              top: -45,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: peach.withValues(alpha: 0.25),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 18,
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.camera_alt_rounded,
                    size: desktop ? 65 : 45,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 25),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Scan Pakaian',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'Mulai Analisis Sekarang →',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // MENU CARD

  Widget _buildMenuCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String subtitle,
    required bool horizontal,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.96),
      borderRadius: BorderRadius.circular(25),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          padding: EdgeInsets.all(horizontal ? 18 : 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            border: Border.all(
              color: const Color(0xFFFFE7D9),
            ),
            boxShadow: [
              BoxShadow(
                color: navy.withValues(alpha: 0.05),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: horizontal
              ? Row(
                  children: [
                    Icon(icon, color: iconColor, size: 55),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            label,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: cream,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.chevron_right_rounded,
                        color: navy,
                        size: 30,
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: iconColor, size: 37),
                    const SizedBox(height: 7),
                    Text(
                      label,
                      style: const TextStyle(
                        color: navy,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  // SIDEBAR

  Widget _buildSidebar(BuildContext context) {
    return Column(
      children: [
        _buildTipsCard(context),
        const SizedBox(height: 22),
        _buildStyleCard(),
      ],
    );
  }

  // TIPS FASHION

  Widget _buildTipsCard(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.97),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xFFFFE7D9)),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.06),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const Row(
            children: [
              Text('💡', style: TextStyle(fontSize: 30)),
              SizedBox(width: 10),
              Text(
                'Tips Fashion',
                style: TextStyle(
                  color: navy,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/images/outfitku_tips_blazer.png',
              height: 150,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 150,
                color: cream,
                child: const Icon(
                  Icons.checkroom_rounded,
                  size: 80,
                  color: Color(0xFFDDAF8D),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Padukan warna netral untuk tampilan yang lebih elegan!',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: navy,
              fontSize: 16,
              height: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: 190,
            height: 48,
            child: ElevatedButton(
              onPressed: () => _showTips(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: peach,
                foregroundColor: navy,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                'Lihat Tips →',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // BEST STYLE

  Widget _buildStyleCard() {
    return Container(
      width: double.infinity,
      height: 240,
      decoration: BoxDecoration(
        color: const Color(0xFFFFD9C2),
        borderRadius: BorderRadius.circular(28),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/outfitku_best_style.png',
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (_, __, ___) => Container(
                color: const Color(0xFFFFD9C2),
                child: const Icon(
                  Icons.face_3_rounded,
                  size: 120,
                  color: Color(0xFFDDAF8D),
                ),
              ),
            ),
          ),
          const Positioned(
            left: 18,
            top: 25,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Be Your',
                  style: TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Best Style ♥',
                  style: TextStyle(
                    color: navy,
                    fontSize: 15,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // NAVIGASI SCAN

  void _goScan(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanTypePage(
          onScanDone: onAddHistory,
          onFavoriteToggle: _toggleFavorite,
          isFavorite: _isFavorite,
        ),
      ),
    );
  }

  // DIALOG TIPS

  void _showTips(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cream,
        title: const Text(
          'Tips Fashion ✨',
          style: TextStyle(
            color: navy,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: const Text(
          'Gunakan warna netral seperti cream, putih, beige, dan navy untuk menciptakan tampilan yang elegan. Padukan dengan warna aksen agar outfit lebih menarik!',
          style: TextStyle(
            height: 1.6,
            color: muted,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Mengerti',
              style: TextStyle(color: navy),
            ),
          ),
        ],
      ),
    );
  }
}

// BACKGROUND OUTFITKU

class OutfitBackgroundPainter extends CustomPainter {
  const OutfitBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    final backgroundPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFFFF5ED),
          Color(0xFFFFF9F5),
          Color(0xFFFFEEE4),
        ],
      ).createShader(rect);

    canvas.drawRect(rect, backgroundPaint);

    final peachPaint = Paint()
      ..color = const Color(0xFFFFD2B5).withValues(alpha: 0.65);

    final peachLight = Paint()
      ..color = const Color(0xFFFFE1CE).withValues(alpha: 0.65);

    // Kiri atas
    canvas.drawCircle(
      Offset(-size.width * 0.02, size.height * 0.08),
      size.width * 0.23,
      peachPaint,
    );

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.24, -20),
        width: size.width * 0.43,
        height: size.height * 0.12,
      ),
      peachLight,
    );

    // Kanan atas
    canvas.drawCircle(
      Offset(size.width * 1.03, size.height * 0.15),
      size.width * 0.19,
      peachLight,
    );

    // Kiri bawah
    final bottomPath = Path()
      ..moveTo(0, size.height * 0.83)
      ..quadraticBezierTo(
        size.width * 0.12,
        size.height * 0.94,
        size.width * 0.28,
        size.height * 0.88,
      )
      ..quadraticBezierTo(
        size.width * 0.39,
        size.height * 0.85,
        size.width * 0.47,
        size.height,
      )
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(bottomPath, peachPaint);

    // Kanan bawah
    final rightPath = Path()
      ..moveTo(size.width, size.height * 0.88)
      ..quadraticBezierTo(
        size.width * 0.84,
        size.height * 0.91,
        size.width * 0.78,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(rightPath, peachLight);

    // Daun dekoratif
    final leafPaint = Paint()
      ..color = const Color(0xFFFFB989).withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final stem = Path()
      ..moveTo(5, size.height * 0.92)
      ..quadraticBezierTo(
        20,
        size.height * 0.85,
        8,
        size.height * 0.77,
      );

    canvas.drawPath(stem, leafPaint);

    for (int i = 0; i < 5; i++) {
      final y = size.height * (0.79 + i * 0.025);
      final x = 10.0 + i * 2;

      final leaf = Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(
          x + 25,
          y - 25,
          x + 18,
          y - 5,
        )
        ..quadraticBezierTo(
          x + 10,
          y + 5,
          x,
          y,
        );

      canvas.drawPath(leaf, leafPaint);
    }
  }

  @override
  bool shouldRepaint(covariant OutfitBackgroundPainter oldDelegate) {
    return false;
  }
}
