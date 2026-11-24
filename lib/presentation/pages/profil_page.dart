import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/models/user_model.dart';

class ProfilPage extends StatelessWidget {
  final VoidCallback onLogout;
  final UserModel? user;

  const ProfilPage({super.key, required this.onLogout, this.user});

  @override
  Widget build(BuildContext context) {
    return WarmBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header title
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Profil',
                    style:
                        Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.navy,
                            ),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Avatar section
              Center(
                child: Stack(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.peachLight,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.peach.withAlpha(80),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_rounded,
                        size: 56,
                        color: AppColors.peach,
                      ),
                    ),
                    // Edit pencil badge
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: AppColors.navy,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Name & email
              Text(
                (user?.name.isNotEmpty ?? false)
                    ? user!.name
                    : 'Pengguna OutfitKu',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                (user?.email.isNotEmpty ?? false)
                    ? user!.email
                    : 'user@outfitku.id',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 36),

              // Menu list
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildMenuCard(
                      context,
                      icon: Icons.settings_rounded,
                      label: 'Pengaturan Aplikasi',
                      onTap: () => _showSnackbar(context, 'Pengaturan'),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context,
                      icon: Icons.info_rounded,
                      label: 'Tentang Aplikasi',
                      onTap: () => _showAboutDialog(context),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context,
                      icon: Icons.help_rounded,
                      label: 'Bantuan',
                      onTap: () => _showSnackbar(context, 'Bantuan'),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context,
                      icon: Icons.logout_rounded,
                      label: 'Keluar',
                      isDestructive: true,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // App version footer
              Text(
                'OutfitKu v1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withAlpha(150),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your Style, Your Combination ✨',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withAlpha(120),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.heartRed : AppColors.navy;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withAlpha(12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withAlpha(isDestructive ? 20 : 15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? AppColors.heartRed : AppColors.navy,
                    ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackbar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature akan tersedia segera'),
        backgroundColor: AppColors.navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Tentang OutfitKu',
            style: TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.navy)),
        content: const Text(
          'OutfitKu adalah aplikasi rekomendasi padu-padan pakaian berdasarkan harmoni warna.\n\n'
          'Versi: 1.0.0\n'
          'Dikembangkan oleh Tim Pemograman Mobile 2\n'
          'Semester 7 — 2024/2025',
          style: TextStyle(height: 1.6),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup',
                style: TextStyle(color: AppColors.navy,
                    fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar',
            style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy)),
        content: const Text('Apakah kamu yakin ingin keluar dari OutfitKu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.heartRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              onLogout();
            },
            child: const Text('Keluar',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
