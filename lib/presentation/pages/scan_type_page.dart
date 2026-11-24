import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/wardrobe_models.dart';
import 'scan_page.dart';

/// Halaman 4: Pilih Jenis Pakaian - Atasan / Bawahan / Outfit Lengkap
class ScanTypePage extends StatelessWidget {
  final void Function(OutfitHistory) onScanDone;
  final void Function(FavoriteItem, bool add) onFavoriteToggle;
  final bool Function(int productId) isFavorite;

  const ScanTypePage({
    super.key,
    required this.onScanDone,
    required this.onFavoriteToggle,
    required this.isFavorite,
  });

  void _proceed(BuildContext ctx, String clothingType, ImageSource source) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => ScanPage(
          clothingType: clothingType,
          initialSource: source,
          onScanDone: onScanDone,
          onFavoriteToggle: onFavoriteToggle,
          isFavorite: isFavorite,
        ),
      ),
    );
  }

  void _showSourceDialog(BuildContext ctx, String clothingType) {
    showModalBottomSheet(
      context: ctx,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pilih Sumber Foto',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'untuk $clothingType',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _proceed(ctx, clothingType, ImageSource.camera);
                        },
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: const Text('Ambil Foto\n(Kamera)',
                            textAlign: TextAlign.center),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(ctx);
                          _proceed(ctx, clothingType, ImageSource.gallery);
                        },
                        icon: const Icon(Icons.photo_library_rounded),
                        label: const Text('Pilih\nGaleri',
                            textAlign: TextAlign.center),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Scan Pakaian'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pilih jenis foto yang ingin dianalisis',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 20),

            _buildTypeCard(
              context,
              clothingType: 'Atasan',
              subtitle: 'Contoh: kemeja, kaos',
              icon: Icons.dry_cleaning_rounded,
              onTap: () => _showSourceDialog(context, 'Atasan'),
            ),
            const SizedBox(height: 14),
            _buildTypeCard(
              context,
              clothingType: 'Bawahan',
              subtitle: 'Contoh: celana, rok',
              icon: Icons.style_rounded,
              onTap: () => _showSourceDialog(context, 'Bawahan'),
            ),
            const SizedBox(height: 14),
            _buildTypeCard(
              context,
              clothingType: 'Outfit Lengkap',
              subtitle: 'Atasan + Bawahan',
              icon: Icons.checkroom_rounded,
              onTap: () => _showSourceDialog(context, 'Outfit Lengkap'),
            ),

            const SizedBox(height: 28),
            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Atau',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textMuted)),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 20),

            // Tombol bawah langsung
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _proceed(context, 'Atasan', ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: const Text('Ambil Foto\n(Kamera)',
                        textAlign: TextAlign.center),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        _proceed(context, 'Atasan', ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Pilih dari\nGaleri',
                        textAlign: TextAlign.center),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeCard(
    BuildContext context, {
    required String clothingType,
    required String subtitle,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 30, color: AppColors.textPrimary),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothingType,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '($subtitle)',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
