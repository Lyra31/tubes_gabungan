import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/models/wardrobe_models.dart';

class RiwayatPage extends StatelessWidget {
  final List<OutfitHistory> history;

  const RiwayatPage({super.key, required this.history});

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
                        return _buildHistoryCard(context, item, index);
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

  Widget _buildHistoryCard(
      BuildContext context, OutfitHistory item, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.cardWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withAlpha(15),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Thumbnail / Color preview
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: item.localImageBytes != null
                    ? null
                    : AppColors.peachLight,
              ),
              clipBehavior: Clip.antiAlias,
              child: item.localImageBytes != null
                  ? Image.memory(
                      item.localImageBytes!,
                      fit: BoxFit.cover,
                    )
                  : Center(
                      child: Icon(
                        _getClothingIcon(item.clothingType),
                        color: AppColors.peach,
                        size: 28,
                      ),
                    ),
            ),
            const SizedBox(width: 14),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.navy.withAlpha(15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item.clothingType,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(item.scannedAt),
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Warna Dominan',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      // Color swatch
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          color: _hexToColor(item.detectedColor),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: Colors.white, width: 2),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(30),
                              blurRadius: 4,
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        item.detectedColor.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(width: 10),
                      if (item.harmonyType.isNotEmpty)
                        Text(
                          '• ${item.harmonyType}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.peach,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Arrow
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

  IconData _getClothingIcon(String type) {
    switch (type.toLowerCase()) {
      case 'atasan':
        return Icons.dry_cleaning_rounded;
      case 'bawahan':
        return Icons.local_laundry_service_rounded;
      case 'outfit lengkap':
        return Icons.checkroom_rounded;
      default:
        return Icons.checkroom_rounded;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      '', 'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agt', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    return '${date.day} ${months[date.month]} ${date.year}';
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
