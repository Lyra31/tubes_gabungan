import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/wardrobe_models.dart';
import 'scan_page.dart';

/// Halaman 4: Scan Pakaian Otomatis (CNN mendeteksi Atasan / Bawahan)
class ScanTypePage extends StatefulWidget {
  final void Function(OutfitHistory) onScanDone;
  final void Function(FavoriteItem, bool add) onFavoriteToggle;
  final bool Function(int productId) isFavorite;
  final VoidCallback? onOpenFavorit;

  const ScanTypePage({
    super.key,
    required this.onScanDone,
    required this.onFavoriteToggle,
    required this.isFavorite,
    this.onOpenFavorit,
  });

  @override
  State<ScanTypePage> createState() => _ScanTypePageState();
}

class _ScanTypePageState extends State<ScanTypePage> {
  String _selectedGender = 'Wanita';

  void _proceed(ImageSource source) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanPage(
          clothingType: 'auto',
          gender: _selectedGender,
          initialSource: source,
          onScanDone: widget.onScanDone,
          onFavoriteToggle: widget.onFavoriteToggle,
          isFavorite: widget.isFavorite,
          onOpenFavorit: widget.onOpenFavorit,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Scan Pakaian'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.auto_awesome_rounded,
                color: AppColors.accent, size: 22),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Header ilustratif hangat
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.peachLight,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.peach.withAlpha(100),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(
                Icons.checkroom_rounded,
                color: AppColors.navy,
                size: 30,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Scan Pakaian Otomatis',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih gender outfit, lalu foto pakaian apa saja — AI akan otomatis mendeteksi Atasan atau Bawahan',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 22),

            // ── Pilih Gender (Wanita / Pria) ──
            Row(
              children: [
                Expanded(
                  child: _buildGenderChip(
                    label: 'Wanita',
                    imageAsset: 'assets/images/gender_wanita.jpg',
                    isSelected: _selectedGender == 'Wanita',
                    onTap: () => setState(() => _selectedGender = 'Wanita'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildGenderChip(
                    label: 'Pria',
                    imageAsset: 'assets/images/gender_pria.jpg',
                    isSelected: _selectedGender == 'Pria',
                    onTap: () => setState(() => _selectedGender = 'Pria'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ── Info Deteksi Otomatis CNN + K-Means + KNN ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.peachDark),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.peach.withAlpha(60),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.peachLight,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.accent, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Deteksi Otomatis Cerdas (AI)',
                          style: TextStyle(
                            fontSize: 14.5,
                            color: AppColors.navy,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Langsung foto baju atau celana ($_selectedGender). Sistem otomatis mendeteksi jenis pakaian, mengekstrak warna dominan, dan mencarikan padanan yang serasi.',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 26),

            const Row(
              children: [
                Expanded(child: Divider()),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text('Pilih Sumber Foto',
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted)),
                ),
                Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 18),

            // Tombol aksi kamera & galeri
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _proceed(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_rounded, size: 18),
                    label: const Text('Ambil Foto\n(Kamera)',
                        textAlign: TextAlign.center),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _proceed(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_rounded, size: 18),
                    label: const Text('Pilih dari\nGaleri',
                        textAlign: TextAlign.center),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: AppColors.surface,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderChip({
    required String label,
    required String imageAsset,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.navy : AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppColors.navy : AppColors.border,
            width: 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.navy.withAlpha(45),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? AppColors.peach : AppColors.border,
                  width: 1.5,
                ),
              ),
              child: ClipOval(
                child: Image.asset(
                  imageAsset,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 9),
            Text(
              'Outfit $label',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: isSelected ? Colors.white : AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
