import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/wardrobe_models.dart';

/// Halaman 8 - Tab Favorit
class FavoritPage extends StatelessWidget {
  final List<FavoriteItem> favorites;
  final void Function(int productId) onRemove;

  const FavoritPage({
    super.key,
    required this.favorites,
    required this.onRemove,
  });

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Favorit')),
      body: favorites.isEmpty
          ? _buildEmpty()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: favorites.length,
              itemBuilder: (ctx, i) => _buildCard(ctx, favorites[i]),
            ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: AppColors.surfaceWarm,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.favorite_outline_rounded,
              size: 44,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada favorit',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tekan ikon hati pada rekomendasi\nuntuk menyimpannya ke sini',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext ctx, FavoriteItem item) {
    final rec    = item.recommendation;
    final imgUrl = _fmtUrl(rec.imageUrl);
    final color  = AppColors.fromHex(rec.hexCode);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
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
          // Foto produk
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 80,
              height: 90,
              color: AppColors.surfaceWarm,
              child: imgUrl.isNotEmpty
                  ? CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover,
                      errorWidget: (_, __, ___) =>
                          const Icon(Icons.checkroom_outlined, color: AppColors.textMuted))
                  : const Icon(Icons.checkroom_outlined, color: AppColors.textMuted),
            ),
          ),
          const SizedBox(width: 14),

          // Info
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
                      fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Dari: ${item.detectedColor} ${item.clothingType}',
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.textMuted),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Tombol hapus
          GestureDetector(
            onTap: () => onRemove(rec.id),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.heart.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.favorite_rounded,
                  size: 20, color: AppColors.heart),
            ),
          ),
        ],
      ),
    );
  }
}
