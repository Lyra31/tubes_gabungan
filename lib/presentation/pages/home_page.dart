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
  static const Color cream = Color(0xFFFAF0E6); // Coksu terang cerah
  static const Color peach = Color(0xFFFAD4C6); // Pink-peach lembut cerah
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
                          _buildHeader(context, desktop),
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

  Widget _buildHeader(BuildContext context, bool desktop) {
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
            GestureDetector(
              onTap: () => _showNotifications(context),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: navy.withValues(alpha: 0.08),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.notifications_rounded,
                      color: navy,
                      size: 24,
                    ),
                  ),
                  Positioned(
                    right: 11,
                    top: 11,
                    child: Container(
                      width: 9,
                      height: 9,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF786A),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
                ],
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
        height: desktop ? 168 : 142,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF1A2E47),
              Color(0xFF1A2E47),
              Color(0xFF233954),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1A2E47).withValues(alpha: 0.24),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // Foto rak pakaian estetik di sisi kanan dengan gradasi menyatu ke Navy
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: desktop ? 270 : 195,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    'assets/images/banner_scan_rack.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        stops: const [0.0, 0.35, 0.75, 1.0],
                        colors: [
                          const Color(0xFF1A2E47),
                          const Color(0xFF1A2E47).withValues(alpha: 0.85),
                          const Color(0xFF1A2E47).withValues(alpha: 0.18),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Sparkle aksen halus di pojok kanan atas
            Positioned(
              right: 16,
              top: 12,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: const Color(0xFF1A2E47).withValues(alpha: 0.45),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 18,
              ),
              child: Row(
                children: [
                  // Kotak kamera frosted-glass
                  Container(
                    width: desktop ? 74 : 62,
                    height: desktop ? 74 : 62,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFE0C7).withValues(alpha: 0.35),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.camera_enhance_rounded,
                      size: desktop ? 36 : 30,
                      color: const Color(0xFFFFE8D6),
                    ),
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6C6A5).withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            '✨ Padu Padan Pintar',
                            style: TextStyle(
                              color: Color(0xFFFFE4CE),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Scan Pakaian',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Mulai Analisis Sekarang →',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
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
        _buildStyleCard(context),
      ],
    );
  }

  // TIPS FASHION

  Widget _buildTipsCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _showTips(context),
      child: Container(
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
    ),
    );
  }

  // BEST STYLE (Inspirasi Gaya & Undertone Kulit)

  Widget _buildStyleCard(BuildContext context) {
    return GestureDetector(
      onTap: () => _showStyleGuide(context),
      child: Container(
        width: double.infinity,
        height: 240,
        decoration: BoxDecoration(
          color: const Color(0xFFFFD9C2),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: navy.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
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
            // Gradient halus agar teks terbaca elegan
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.bottomLeft,
                    colors: [
                      Colors.transparent,
                      const Color(0xFFFAF6F1).withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 18,
              top: 22,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Be Your',
                    style: TextStyle(
                      color: navy,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Best Style ♥',
                    style: TextStyle(
                      color: navy,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: navy.withValues(alpha: 0.1),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('✨', style: TextStyle(fontSize: 12)),
                    SizedBox(width: 5),
                    Text(
                      'Cek Warna & Undertone →',
                      style: TextStyle(
                        color: navy,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NOTIFIKASI SHEET

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetCtx).size.height * 0.78,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0D6CA),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEDE2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: navy,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Notifikasi OutfitKu',
                        style: TextStyle(
                          color: navy,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: navy.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '4 Info',
                        style: TextStyle(
                          color: navy,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 1. Inspirasi Palet Warna Hari Ini
                _notifItem(
                  icon: Icons.palette_rounded,
                  iconColor: const Color(0xFFD4875E),
                  title: 'Inspirasi Palet Hari Ini',
                  desc:
                      'Padukan warna Cream atau Beige dengan Navy untuk kesan bersih, rapi, dan elegan!',
                  time: 'Hari ini',
                  swatches: const [
                    Color(0xFFF5E6D3),
                    Color(0xFFC3B091),
                    Color(0xFF183456),
                  ],
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _showTips(context);
                  },
                ),
                const SizedBox(height: 10),

                // 2. Update Katalog & Gender
                _notifItem(
                  icon: Icons.checkroom_rounded,
                  iconColor: const Color(0xFF3E7BFA),
                  title: '17.200+ Katalog Siap Dipadukan',
                  desc:
                      'Tersedia pilihan Outfit Wanita & Pria lengkap untuk Atasan maupun Bawahan.',
                  time: 'Baru',
                ),
                const SizedBox(height: 10),

                // 3. Koleksi Favorit
                _notifItem(
                  icon: Icons.favorite_rounded,
                  iconColor: const Color(0xFFE25555),
                  title: 'Koleksi Favoritmu',
                  desc: favorites.isEmpty
                      ? 'Belum ada favorit tersimpan. Scan pakaianmu lalu ketuk ❤️ pada rekomendasi!'
                      : 'Kamu punya ${favorites.length} outfit serasi tersimpan. Ketuk untuk melihatnya.',
                  time: 'Akun aktif',
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    onSwitchTab(1);
                  },
                ),
                const SizedBox(height: 10),

                // 4. Panduan Undertone Kulit
                _notifItem(
                  icon: Icons.face_retouching_natural_rounded,
                  iconColor: const Color(0xFF2E9E6B),
                  title: 'Panduan Warna & Undertone',
                  desc:
                      'Cek warna outfit paling cocok untuk Warm, Cool, atau Neutral skin tone kamu.',
                  time: 'Tips',
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _showStyleGuide(context);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _notifItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
    required String time,
    List<Color>? swatches,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFFFE7D9)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: cream,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            time,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      desc,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    if (swatches != null && swatches.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ...swatches.map(
                            (c) => Container(
                              width: 16,
                              height: 16,
                              margin: const EdgeInsets.only(right: 6),
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: const Color(0xFFE2D6CA),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          const Text(
                            'Lihat Tips →',
                            style: TextStyle(
                              color: navy,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // PANDUAN UNDERTONE KULIT (DARI KARTU BEST STYLE)

  void _showStyleGuide(BuildContext context) {
    final tones = [
      (
        'Warm Undertone',
        'Cocok untuk kulit kuning langsat hingga sawo matang dengan urat nadi kehijauan.',
        'Pilih warna hangat: Cream, Terracotta, Olive, Peach, & Mocca.',
        const [Color(0xFFF5EDE3), Color(0xFFD4875E), Color(0xFF6B7F5E)],
      ),
      (
        'Cool Undertone',
        'Cocok untuk kulit cerah atau rona kemerahan dengan urat nadi kebiruan.',
        'Pilih warna sejuk: Navy, Sky Blue, Charcoal, Emerald, & Putih Bersih.',
        const [Color(0xFF1E2D3D), Color(0xFF9BB5D6), Color(0xFF374151)],
      ),
      (
        'Neutral Undertone',
        'Perpaduan seimbang antara hangat & sejuk—fleksibel memakai hampir semua warna!',
        'Paling memukau dengan: Beige, Dusty Pink, Denim, & Soft Grey.',
        const [Color(0xFFD8C9B9), Color(0xFFE8B4B8), Color(0xFF6A8CAF)],
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0D6CA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Be Your Best Style ♥',
              style: TextStyle(
                color: navy,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Selain serasi antara atasan & bawahan, memilih warna sesuai undertone kulit membuat wajah terlihat lebih cerah dan segar.',
              style: TextStyle(
                color: muted,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 18),
            ...tones.map(
              (t) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFE7D9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.$1,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Row(
                          children: t.$4
                              .map(
                                (c) => Container(
                                  width: 18,
                                  height: 18,
                                  margin: const EdgeInsets.only(left: 5),
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: const Color(0xFFE5DDD3),
                                        width: 1.5),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      t.$2,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      t.$3,
                      style: const TextStyle(
                        color: Color(0xFFD4875E),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
          onOpenFavorit: () => onSwitchTab(1),
        ),
      ),
    );
  }

  // DIALOG / SHEET TIPS FASHION

  void _showTips(BuildContext context) {
    final palettes = [
      (
        'Netral Klasik (Timeless)',
        'Cocok untuk kuliah, kantor, hingga acara formal. Selalu terlihat bersih dan berkelas.',
        const [Color(0xFFFAF6F1), Color(0xFFD8C9B9), Color(0xFF1E2D3D)],
        'Cream • Beige • Navy',
      ),
      (
        'Earth Tone Hangat',
        'Memberi kesan lembut, aesthetic, dan hangat untuk tampilan kasual sehari-hari.',
        const [Color(0xFFF5EDE3), Color(0xFFD4875E), Color(0xFF6E4B32)],
        'Ivory • Terracotta • Mocca',
      ),
      (
        'Monokromatik Senada',
        'Satu turunan warna dengan gradasi terang-gelap agar siluet tubuh terlihat lebih jenjang.',
        const [Color(0xFFB8D4E8), Color(0xFF4A6FA5), Color(0xFF1E2D3D)],
        'Sky Blue • Denim • Navy',
      ),
      (
        'Kontras Modern',
        'Padukan warna tenang dengan satu aksen segar agar outfit terlihat hidup dan standout.',
        const [Color(0xFF6B7F5E), Color(0xFFF0D5C0), Color(0xFF2D2E43)],
        'Olive • Peach • Charcoal',
      ),
    ];

    final quickTips = [
      (
        Icons.looks_3_rounded,
        'Aturan Maksimal 3 Warna',
        'Batasi outfit dalam 1 warna utama, 1 warna netral pendukung, dan 1 aksen kecil agar tampilan tetap rapi.',
      ),
      (
        Icons.texture_rounded,
        'Seimbangkan Motif & Polos',
        'Jika atasan sudah bermotif atau bertekstur ramai, pilih bawahan polos berwarna netral dari palet yang sama.',
      ),
      (
        Icons.accessibility_new_rounded,
        'Proporsi Atasan & Bawahan',
        'Atasan potongan longgar (oversized) paling pas dipadukan dengan bawahan berpotongan lurus atau slim.',
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cream,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetCtx) => DraggableScrollableSheet(
        initialChildSize: 0.82,
        maxChildSize: 0.94,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
          children: [
            Center(
              child: Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0D6CA),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),

            // Header Tips
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: navy,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: peach,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text('💡', style: TextStyle(fontSize: 24)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tips Fashion OutfitKu',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Panduan padu padan warna agar tampil elegan & percaya diri',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            const Text(
              'Inspirasi Palet Warna',
              style: TextStyle(
                color: navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            ...palettes.map(
              (p) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFE7D9)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.$1,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Row(
                          children: p.$3
                              .map(
                                (c) => Container(
                                  width: 18,
                                  height: 18,
                                  margin: const EdgeInsets.only(left: 5),
                                  decoration: BoxDecoration(
                                    color: c,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                        color: const Color(0xFFE5DDD3),
                                        width: 1.5),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      p.$4,
                      style: const TextStyle(
                        color: Color(0xFFD4875E),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.$2,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            const Text(
              'Trik Mix & Match Harian',
              style: TextStyle(
                color: navy,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),

            ...quickTips.map(
              (t) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFFFE7D9)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: peach.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(t.$1, color: navy, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            t.$2,
                            style: const TextStyle(
                              color: navy,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            t.$3,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 12,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
