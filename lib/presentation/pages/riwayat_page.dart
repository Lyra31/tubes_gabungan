import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/models/wardrobe_models.dart';
import 'analisis_warna_page.dart';

class RiwayatPage extends StatelessWidget {
  final List<OutfitHistory> history;
  final void Function(String id)? onDelete;
  final void Function(FavoriteItem, bool add)? onFavoriteToggle;
  final bool Function(int productId)? isFavorite;
  final VoidCallback? onOpenFavorit;

  const RiwayatPage({
    super.key,
    required this.history,
    this.onDelete,
    this.onFavoriteToggle,
    this.isFavorite,
    this.onOpenFavorit,
  });

  String _formatUrl(String? url) {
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

  void _openDetail(BuildContext context, OutfitHistory item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AnalisisWarnaPage(
          scanResult: item.result,
          localImageBytes: item.localImageBytes,
          clothingType: item.clothingType,
          onScanDone: (_) {},
          onFavoriteToggle: onFavoriteToggle ?? (_, __) {},
          isFavorite: isFavorite ?? (_) => false,
          onOpenFavorit: onOpenFavorit,
          saveToHistory: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WarmBackground(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.cardWhite,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.navy.withAlpha(20),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.history_rounded,
                        color: AppColors.navy, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Riwayat',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                  ),
                  const Spacer(),
                  if (history.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.peachLight,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${history.length} Scan',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Content
            Expanded(
              child: history.isEmpty
                  ? _buildEmptyState(context)
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: history.length,
                      itemBuilder: (context, index) {
                        final item = history[index];
                        return _buildHistoryCard(context, item);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: const BoxDecoration(
              color: AppColors.peachLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.history_rounded,
              size: 48,
              color: AppColors.peach.withAlpha(180),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum ada riwayat',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Scan pakaianmu dan hasil analisis\nakan tersimpan di sini.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, OutfitHistory item) {
    final imgUrl = _formatUrl(
        item.previewImageUrl ?? item.result.detectedShirt.previewImageUrl);
    final recCount = item.result.recommendations.length;
    final pairTarget = item.clothingType == 'Atasan' ? 'Bawahan' : 'Atasan';

    return GestureDetector(
      onTap: () => _openDetail(context, item),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withAlpha(15),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Thumbnail foto pakaian
              Container(
                width: 70,
                height: 82,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: AppColors.peachLight,
                ),
                clipBehavior: Clip.antiAlias,
                child: item.localImageBytes != null
                    ? Image.memory(
                        item.localImageBytes!,
                        fit: BoxFit.cover,
                      )
                    : imgUrl.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: imgUrl,
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Icon(
                              _getClothingIcon(item.clothingType),
                              color: AppColors.accent,
                              size: 28,
                            ),
                          )
                        : Center(
                            child: Icon(
                              _getClothingIcon(item.clothingType),
                              color: AppColors.accent,
                              size: 28,
                            ),
                          ),
              ),
              const SizedBox(width: 14),

              // Info hasil analisis
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withAlpha(15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item.clothingType,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _formatDate(item.scannedAt),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (onDelete != null)
                          GestureDetector(
                            onTap: () => onDelete!(item.id),
                            child: const Padding(
                              padding: EdgeInsets.only(left: 4),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Warna Dominan + Swatch
                    Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: _hexToColor(item.detectedHex),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(30),
                                blurRadius: 4,
                              )
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${item.detectedColor} (${item.detectedHex.toUpperCase()})',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),

                    // Harmoni & jumlah rekomendasi
                    Text.rich(
                      TextSpan(
                        children: [
                          if (item.harmonyType.isNotEmpty) ...[
                            TextSpan(
                              text: item.harmonyType,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.accent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const TextSpan(
                              text: ' • ',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                          TextSpan(
                            text: '$recCount Rekomendasi $pairTarget',
                            style: const TextStyle(
                              fontSize: 11.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),

              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getClothingIcon(String type) {
    switch (type.toLowerCase()) {
      case 'atasan':
        return Icons.dry_cleaning_rounded;
      case 'bawahan':
        return Icons.style_rounded;
      default:
        return Icons.checkroom_rounded;
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${date.day} ${months[date.month]} ${date.year}, $hh:$mm';
  }

  Color _hexToColor(String hex) {
    try {
      final h = hex.replaceAll('#', '');
      if (h.length == 6) {
        return Color(int.parse('FF$h', radix: 16));
      }
    } catch (_) {}
    return AppColors.peach;
  }
}
