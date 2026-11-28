import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/wardrobe_models.dart';
import 'scan_page.dart';

/// Halaman 4: Pilih Jenis Pakaian — Atasan / Bawahan (sesuai flowchart)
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
  String _selected = 'Atasan';
  String _selectedGender = 'Wanita';

  void _proceed(ImageSource source) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ScanPage(
          clothingType: _selected,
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
              'Pilih Jenis Pakaian',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pilih kategori foto pakaian yang ingin dianalisis',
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

            const SizedBox(height: 16),

            // ── Kartu Atasan ──
            _buildTypeCard(
              clothingType: 'Atasan',
              subtitle: _selectedGender == 'Wanita'
                  ? 'Contoh: blouse, kemeja, kaos, blazer'
                  : 'Contoh: kemeja, kaos, polo, jaket',
              imageAsset: _selectedGender == 'Wanita'
                  ? 'assets/images/atasan_wanita.jpg'
                  : 'assets/images/atasan_pria.jpg',
              accentBg: const Color(0xFFFFEFE3),
              isSelected: _selected == 'Atasan',
              onTap: () => setState(() => _selected = 'Atasan'),
            ),
            const SizedBox(height: 14),

            // ── Kartu Bawahan ──
            _buildTypeCard(
              clothingType: 'Bawahan',
              subtitle: _selectedGender == 'Wanita'
                  ? 'Contoh: kulot, celana bahan, jeans, rok'
                  : 'Contoh: celana chino, jeans, trousers',
              imageAsset: _selectedGender == 'Wanita'
                  ? 'assets/images/bawahan_wanita.jpg'
                  : 'assets/images/bawahan_pria.jpg',
              accentBg: const Color(0xFFE9EFF6),
              isSelected: _selected == 'Bawahan',
              onTap: () => setState(() => _selected = 'Bawahan'),
            ),

            const SizedBox(height: 24),

            // Info rekomendasi hasil
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.peachDark),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.peachLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.auto_awesome_rounded,
                        color: AppColors.accent, size: 16),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _selected == 'Atasan'
                          ? 'Scan Atasan ($_selectedGender) → Mendapatkan rekomendasi Bawahan $_selectedGender yang serasi'
                          : 'Scan Bawahan ($_selectedGender) → Mendapatkan rekomendasi Atasan $_selectedGender yang serasi',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.4,
                      ),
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

  Widget _buildTypeCard({
    required String clothingType,
    required String subtitle,
    required String imageAsset,
    required Color accentBg,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFDF7F0) : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.accent : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.peach.withAlpha(110)
                  : Colors.black.withAlpha(8),
              blurRadius: isSelected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: accentBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? AppColors.peach.withAlpha(180)
                      : AppColors.border.withAlpha(120),
                  width: 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.asset(
                imageAsset,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    clothingType,
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w800,
                      color: isSelected
                          ? AppColors.navy
                          : AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.accent : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.accent : AppColors.border,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check_rounded,
                      size: 14, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
