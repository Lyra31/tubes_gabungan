import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../data/models/wardrobe_models.dart';
import 'scan_page.dart';

/// Halaman: Pilih Jenis Pakaian
/// Pilihan: Atasan / Bawahan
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

  // Menuju halaman scan
  void _proceed(
    BuildContext context,
    String clothingType,
    ImageSource source,
  ) {
    Navigator.push(
      context,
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

  // Dialog pilihan kamera atau galeri
  void _showSourceDialog(
    BuildContext context,
    String clothingType,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Pilih Sumber Foto',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pilih foto untuk $clothingType',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    // PILIH KAMERA
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);

                          _proceed(
                            context,
                            clothingType,
                            ImageSource.camera,
                          );
                        },
                        icon: const Icon(
                          Icons.camera_alt_rounded,
                          size: 22,
                        ),
                        label: const Text(
                          'Ambil Foto\n(Kamera)',
                          textAlign: TextAlign.center,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // PILIH GALERI
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);

                          _proceed(
                            context,
                            clothingType,
                            ImageSource.gallery,
                          );
                        },
                        icon: const Icon(
                          Icons.photo_library_rounded,
                          size: 22,
                        ),
                        label: const Text(
                          'Pilih Foto\n(Galeri)',
                          textAlign: TextAlign.center,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.textPrimary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 18,
                          ),
                          side: const BorderSide(
                            color: AppColors.border,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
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
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            const Text(
              'Pilih Jenis Pakaian',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Pilih jenis pakaian yang ingin dianalisis '
              'warna dan kecocokannya.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),

            const SizedBox(height: 28),

            // PILIHAN ATASAN
            _buildTypeCard(
              context,
              clothingType: 'Atasan',
              subtitle: 'Contoh: kemeja, kaos, blouse',
              imagePath: 'assets/images/atasan.png',
              onTap: () {
                _showSourceDialog(context, 'Atasan');
              },
            ),

            const SizedBox(height: 16),

            // PILIHAN BAWAHAN
            _buildTypeCard(
              context,
              clothingType: 'Bawahan',
              subtitle: 'Contoh: celana, rok',
              imagePath: 'assets/images/bawahan.png',
              onTap: () {
                _showSourceDialog(context, 'Bawahan');
              },
            ),
          ],
        ),
      ),
    );
  }

  // Widget kartu pilihan jenis pakaian
  Widget _buildTypeCard(
    BuildContext context, {
    required String clothingType,
    required String subtitle,
    required String imagePath,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppColors.border,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // GAMBAR PAKAIAN
            Container(
              width: 65,
              height: 65,
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: AppColors.surfaceWarm,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.checkroom_rounded,
                    size: 34,
                    color: AppColors.textPrimary,
                  );
                },
              ),
            ),

            const SizedBox(width: 18),

            // INFORMASI JENIS PAKAIAN
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothingType,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 17,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
