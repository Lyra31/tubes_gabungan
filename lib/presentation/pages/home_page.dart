import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Halo, Fashionista! ',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text('👋',
                                style: TextStyle(fontSize: 20)),
                          ],
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Temukan padu padan terbaik\nuntuk gaya kamu!',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    // Notification bell
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.navy.withAlpha(15),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.notifications_rounded,
                        color: AppColors.navy,
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Banner Scan Pakaian
              GestureDetector(
                onTap: () => _goScan(context),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  height: 130,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Stack(
                    children: [
                      // Peach blob decoration inside banner
                      Positioned(
                        right: -20,
                        top: -20,
                        child: Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.peach.withAlpha(60),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 30,
                        bottom: -30,
                        child: Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.peach.withAlpha(40),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white.withAlpha(30),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.camera_enhance_rounded,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Scan Pakaian',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Text(
                              'Mulai Analisis Sekarang →',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Grid 4 Menu
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 1.5,
                  children: [
                    _buildMenuCard(
                      icon: Icons.favorite_rounded,
                      iconColor: AppColors.heartRed,
                      label: 'Favorit',
                      onTap: () => onSwitchTab(1),
                    ),
                    _buildMenuCard(
                      icon: Icons.history_rounded,
                      iconColor: AppColors.accent,
                      label: 'Riwayat',
                      onTap: () => onSwitchTab(2),
                    ),
                    _buildMenuCard(
                      icon: Icons.person_rounded,
                      iconColor: AppColors.navy,
                      label: 'Profil',
                      onTap: () => onSwitchTab(3),
                    ),
                    _buildMenuCard(
                      icon: Icons.settings_rounded,
                      iconColor: AppColors.textSecondary,
                      label: 'Pengaturan',
                      onTap: () => onSwitchTab(3),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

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

  Widget _buildMenuCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withAlpha(12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withAlpha(25),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
