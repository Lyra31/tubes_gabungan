import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/recommendation_model.dart';
import '../../data/models/scan_response_model.dart';
import '../../data/models/wardrobe_models.dart';

/// Halaman 7: Rekomendasi Outfit
class RekomendasiPage extends StatefulWidget {
  final ScanResponseModel scanResult;
  final Uint8List? localImageBytes;
  final String clothingType;
  final void Function(FavoriteItem, bool add) onFavoriteToggle;
  final bool Function(int productId) isFavorite;
  final VoidCallback? onOpenFavorit;

  const RekomendasiPage({
    super.key,
    required this.scanResult,
    this.localImageBytes,
    required this.clothingType,
    required this.onFavoriteToggle,
    required this.isFavorite,
    this.onOpenFavorit,
  });

  @override
  State<RekomendasiPage> createState() => _RekomendasiPageState();
}

class _RekomendasiPageState extends State<RekomendasiPage> {
  late Set<int> _favIds;
  final shirt  = '';

  @override
  void initState() {
    super.initState();
    _favIds = widget.scanResult.recommendations
        .where((r) => widget.isFavorite(r.id))
        .map((r) => r.id)
        .toSet();
  }

  void _toggleFav(RecommendationModel rec, {bool silent = false}) {
    final isFav = _favIds.contains(rec.id);
    final item = FavoriteItem(
      id: '${rec.id}_${DateTime.now().millisecondsSinceEpoch}',
      productId: rec.id,
      savedAt: DateTime.now(),
      clothingType: widget.clothingType,
      detectedColor: widget.scanResult.detectedShirt.colorName,
      detectedHex: widget.scanResult.detectedShirt.hexCode,
      recommendation: rec,
    );
    widget.onFavoriteToggle(item, !isFav);
    setState(() {
      if (isFav) {
        _favIds.remove(rec.id);
      } else {
        _favIds.add(rec.id);
      }
    });
    if (!silent) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              isFav ? 'Dihapus dari Favorit' : 'Disimpan ke Favorit! ❤️'),
          duration: const Duration(milliseconds: 1200),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          backgroundColor:
              isFav ? AppColors.textSecondary : AppColors.heart,
        ),
      );
    }
  }

  void _saveAndGoFavorit(List<RecommendationModel> recs) {
    if (_favIds.isEmpty) {
      for (final rec in recs) {
        if (!_favIds.contains(rec.id)) {
          _toggleFav(rec, silent: true);
        }
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_favIds.length} rekomendasi tersimpan di Favorit! ❤️'),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        backgroundColor: AppColors.heart,
      ),
    );
    Navigator.popUntil(context, (r) => r.isFirst);
    widget.onOpenFavorit?.call();
  }

  String _fmtUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var formatted = url;
    if (formatted.contains('localhost:8000')) {
      formatted = formatted.replaceAll('http://localhost:8000', ApiEndpoints.baseStorageUrl);
    }
    if (formatted.contains('127.0.0.1:8000')) {
      formatted = formatted.replaceAll('http://127.0.0.1:8000', ApiEndpoints.baseStorageUrl);
    }
    if (formatted.startsWith('/')) {
      return '${ApiEndpoints.baseStorageUrl}$formatted';
    }
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    final recs = widget.scanResult.recommendations;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: Text(
          widget.clothingType == 'Atasan'
              ? 'Rekomendasi Bawahan'
              : 'Rekomendasi Atasan',
        ),
      ),
      body: Column(
        children: [
          // Info jenis pakaian yang discan
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.navy.withAlpha(12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  widget.clothingType == 'Atasan'
                      ? Icons.dry_cleaning_rounded
                      : Icons.style_rounded,
                  color: AppColors.navy,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    widget.clothingType == 'Atasan'
                        ? 'Scan Atasan → Ini rekomendasi Bawahan yang cocok'
                        : 'Scan Bawahan → Ini rekomendasi Atasan yang cocok',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.navy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Banner "Rekomendasi terbaik untukmu!"
          Container(
            margin: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFFFE082)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('✨', style: TextStyle(fontSize: 16)),
                SizedBox(width: 6),
                Text(
                  'Rekomendasi terbaik untukmu!',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF7B5000),
                  ),
                ),
                SizedBox(width: 6),
                Text('✨', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),

          Expanded(
            child: recs.isEmpty
                ? const Center(
                    child: Text('Tidak ada rekomendasi ditemukan.',
                        style: TextStyle(color: AppColors.textSecondary)))
                : ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: recs.length,
                    itemBuilder: (ctx, i) => _buildRecommendationCard(recs[i]),
                  ),
          ),

          // Bottom buttons
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: recs.isEmpty ? null : () => _saveAndGoFavorit(recs),
                    icon: const Icon(Icons.favorite_rounded, size: 18,
                        color: AppColors.heart),
                    label: Text(_favIds.isEmpty
                        ? 'Simpan Semua'
                        : 'Favorit (${_favIds.length})'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.heart,
                      side: const BorderSide(color: AppColors.heart),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.popUntil(context, (r) => r.isFirst),
                    icon: const Icon(Icons.access_time_outlined, size: 18),
                    label: const Text('Simpan Riwayat'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendationCard(RecommendationModel rec) {
    final isFav = _favIds.contains(rec.id);
    final imgUrl = _fmtUrl(rec.imageUrl);
    final color  = AppColors.fromHex(rec.hexCode);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto produk
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 90,
              height: 110,
              color: AppColors.surfaceWarm,
              child: imgUrl.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: imgUrl,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => const Center(
                        child: Icon(Icons.checkroom_outlined,
                            color: AppColors.textMuted, size: 32),
                      ),
                    )
                  : Center(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.checkroom,
                          color: AppColors.getContrastTextColor(color),
                          size: 28,
                        ),
                      ),
                    ),
            ),
          ),

          const SizedBox(width: 14),

          // Info produk
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rec.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${rec.articleType} • ${rec.baseColour}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),

                // Harmony badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceWarm,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                            color: color, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        rec.harmonyLabel,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Match score + bookmark
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${rec.matchPercentage}% Cocok',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                        ),
                      ),
                    ),

                    // Tombol Bookmark/Favorit
                    GestureDetector(
                      onTap: () => _toggleFav(rec),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isFav
                              ? AppColors.heart.withOpacity(0.1)
                              : AppColors.surfaceWarm,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFav
                              ? Icons.favorite_rounded
                              : Icons.favorite_outline_rounded,
                          size: 20,
                          color: isFav
                              ? AppColors.heart
                              : AppColors.textMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
