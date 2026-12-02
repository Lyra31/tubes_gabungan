import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/scan_response_model.dart';
import '../../data/models/wardrobe_models.dart';
import 'rekomendasi_page.dart';

/// Halaman 6: Analisis Warna
class AnalisisWarnaPage extends StatefulWidget {
  final ScanResponseModel scanResult;
  final Uint8List? localImageBytes;
  final String clothingType;
  final void Function(OutfitHistory) onScanDone;
  final void Function(FavoriteItem, bool add) onFavoriteToggle;
  final bool Function(int productId) isFavorite;
  final VoidCallback? onOpenFavorit;
  final bool saveToHistory;

  const AnalisisWarnaPage({
    super.key,
    required this.scanResult,
    this.localImageBytes,
    required this.clothingType,
    required this.onScanDone,
    required this.onFavoriteToggle,
    required this.isFavorite,
    this.onOpenFavorit,
    this.saveToHistory = true,
  });

  @override
  State<AnalisisWarnaPage> createState() => _AnalisisWarnaPageState();
}

class _AnalisisWarnaPageState extends State<AnalisisWarnaPage> {
  @override
  void initState() {
    super.initState();
    if (widget.saveToHistory) {
      final shirt = widget.scanResult.detectedShirt;
      final harmony = widget.scanResult.harmonyTargets.isNotEmpty
          ? widget.scanResult.harmonyTargets.first
          : null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.onScanDone(OutfitHistory(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          scannedAt: DateTime.now(),
          clothingType: widget.clothingType,
          detectedColor: shirt.colorName,
          detectedHex: shirt.hexCode,
          harmonyType: harmony?.label ?? '',
          previewImageUrl: shirt.previewImageUrl,
          localImageBytes: widget.localImageBytes,
          result: widget.scanResult,
        ));
      });
    }
  }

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

  Color _hexColor(String hex) {
    try {
      return AppColors.fromHex(hex);
    } catch (_) {
      return AppColors.peach;
    }
  }

  @override
  Widget build(BuildContext context) {
    final scanResult = widget.scanResult;
    final localImageBytes = widget.localImageBytes;
    final clothingType = widget.clothingType;
    final onFavoriteToggle = widget.onFavoriteToggle;
    final isFavorite = widget.isFavorite;
    final onOpenFavorit = widget.onOpenFavorit;

    final shirt    = scanResult.detectedShirt;
    final imgUrl   = _formatUrl(shirt.previewImageUrl);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Analisis Warna'),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Foto Pakaian
                  Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceWarm,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: localImageBytes != null
                          ? Image.memory(localImageBytes, fit: BoxFit.cover)
                          : imgUrl.isNotEmpty
                              ? CachedNetworkImage(imageUrl: imgUrl, fit: BoxFit.cover)
                              : const Center(
                                  child: Icon(Icons.checkroom_rounded, size: 60,
                                      color: AppColors.textMuted)),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Badge Hasil Deteksi Otomatis AI (CNN + K-Means)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.peachLight.withAlpha(130),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.peachDark.withAlpha(120)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            color: AppColors.accent, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Terdeteksi Otomatis: $clothingType • Mencari padanan ${clothingType == 'Bawahan' ? 'Atasan' : 'Bawahan'}',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Warna Dominan (murni hasil K-Means dari pakaian yang discan)
                  const Text('Warna Dominan Pakaian',
                      style: TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        _buildColorSwatch(shirt.hexCode, size: 50),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${shirt.colorName} (${shirt.hexCode.toUpperCase()})',
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'Warna utama pakaian yang terdeteksi oleh K-Means',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  // Rekomendasi Warna Padanan (Harmoni Warna)
                  if (scanResult.harmonyTargets.isNotEmpty) ...[
                    Text(
                      'Rekomendasi Warna ${clothingType == 'Bawahan' ? 'Atasan' : 'Bawahan'}',
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: scanResult.harmonyTargets.map((t) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _buildColorSwatch(t.hex, size: 28),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.name,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    t.hex.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontFamily: 'monospace',
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],

                  // Tips Padu Padan
                  if (scanResult.stylingTips.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.peach.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('💡', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Tips Padu Padan',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  scanResult.stylingTips,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Tombol Lanjut ke Rekomendasi
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RekomendasiPage(
                      scanResult: scanResult,
                      localImageBytes: localImageBytes,
                      clothingType: clothingType,
                      onFavoriteToggle: onFavoriteToggle,
                      isFavorite: isFavorite,
                      onOpenFavorit: onOpenFavorit,
                    ),
                  ),
                );
              },
              child: const Text('Lanjut ke Rekomendasi →'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSwatch(String hex, {double size = 36}) {
    final c = _hexColor(hex);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: c.withOpacity(0.3),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
    );
  }
}
