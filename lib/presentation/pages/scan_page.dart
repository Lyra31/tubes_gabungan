import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/wardrobe_models.dart';
import '../bloc/outfit_bloc.dart';
import '../bloc/outfit_event.dart';
import '../bloc/outfit_state.dart';
import 'analisis_warna_page.dart';

/// Halaman 5: Proses Deteksi + Halaman pilih foto
class ScanPage extends StatefulWidget {
  final String clothingType;
  final String gender;
  final ImageSource? initialSource;
  final void Function(OutfitHistory) onScanDone;
  final void Function(FavoriteItem, bool add) onFavoriteToggle;
  final bool Function(int productId) isFavorite;
  final VoidCallback? onOpenFavorit;

  const ScanPage({
    super.key,
    required this.clothingType,
    this.gender = 'Wanita',
    this.initialSource,
    required this.onScanDone,
    required this.onFavoriteToggle,
    required this.isFavorite,
    this.onOpenFavorit,
  });

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  final _picker = ImagePicker();
  XFile? _selectedImage;
  Uint8List? _imageBytes;

  @override
  void initState() {
    super.initState();
    if (widget.initialSource != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pickImage(widget.initialSource!);
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
          source: source, maxWidth: 1200, imageQuality: 85);
      if (file == null) return;
      final bytes = await file.readAsBytes();
      setState(() {
        _selectedImage = file;
        _imageBytes    = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      _showSnack('Gagal membuka foto: $e');
    }
  }

  void _analyzeOutfit() {
    if (_selectedImage == null) return;
    context.read<OutfitBloc>().add(ScanOutfitSubmitted(
      imageFile:    _selectedImage!,
      imageBytes:   _imageBytes,
      clothingType: widget.clothingType,
      gender:       widget.gender,
    ));
  }

  void _showNotDetectedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF3F3),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.search_off_rounded,
                  size: 36, color: AppColors.error),
            ),
            const SizedBox(height: 16),
            const Text(
              'Pakaian Tidak Terdeteksi',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Pastikan pakaian terlihat jelas dan pencahayaan cukup, lalu coba ambil foto ulang.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context); // kembali ke ScanTypePage
                  },
                  child: const Text('Kembali'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    setState(() {
                      _selectedImage = null;
                      _imageBytes = null;
                    });
                  },
                  child: const Text('Pilih Foto\nUlang',
                      textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.error,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OutfitBloc, OutfitState>(
      listener: (ctx, state) {
        if (state is OutfitScanSuccess) {
          Navigator.pushReplacement(
            ctx,
            MaterialPageRoute(
              builder: (_) => AnalisisWarnaPage(
                scanResult:      state.result,
                localImageBytes: state.localImageBytes,
                clothingType:    widget.clothingType,
                onScanDone:      widget.onScanDone,
                onFavoriteToggle:widget.onFavoriteToggle,
                isFavorite:      widget.isFavorite,
                onOpenFavorit:   widget.onOpenFavorit,
              ),
            ),
          );
        } else if (state is OutfitScanFailure) {
          // Cek apakah error karena pakaian tidak terdeteksi
          final msg = state.errorMessage.toLowerCase();
          final isNotDetected = msg.contains('tidak terdeteksi') ||
              msg.contains('not detected') ||
              msg.contains('no clothing') ||
              msg.contains('no garment') ||
              msg.contains('yolo');
          if (isNotDetected) {
            _showNotDetectedDialog();
          } else {
            _showSnack(state.errorMessage);
          }
        }
      },
      builder: (ctx, state) {
        final isLoading = state is OutfitScanLoading;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            leading: const BackButton(),
            title: Text('Scan ${widget.clothingType} (${widget.gender})'),
          ),
          body: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Preview area
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _pickImage(ImageSource.gallery),
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _imageBytes != null
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: _imageBytes != null ? 2 : 1,
                            ),
                          ),
                          child: _imageBytes != null
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(18),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.memory(_imageBytes!,
                                          fit: BoxFit.cover),
                                      Positioned(
                                        top: 10,
                                        right: 10,
                                        child: CircleAvatar(
                                          radius: 20,
                                          backgroundColor: Colors.black54,
                                          child: IconButton(
                                            icon: const Icon(Icons.refresh,
                                                color: Colors.white, size: 18),
                                            onPressed: () =>
                                                _pickImage(ImageSource.gallery),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: const BoxDecoration(
                                        color: AppColors.surfaceWarm,
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.camera_enhance_rounded,
                                        size: 44,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    const Text('Ketuk untuk pilih foto',
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary)),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'Pastikan pakaian terlihat jelas',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textMuted),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Kamera & Galeri
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera_alt_outlined, size: 18),
                            label: const Text('Kamera'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library_outlined,
                                size: 18),
                            label: const Text('Galeri'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Tombol Analisis
                    ElevatedButton.icon(
                      onPressed:
                          (_imageBytes != null && !isLoading) ? _analyzeOutfit : null,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Analisis Harmoni Warna'),
                    ),
                  ],
                ),
              ),

              // Loading Overlay (Halaman 5: Proses Deteksi)
              if (isLoading) _buildDetectionOverlay(state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetectionOverlay(OutfitScanLoading state) {
    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          AppBar(
            leading: const SizedBox(),
            title: const Text('Proses Deteksi'),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height * 0.65,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Foto preview dalam bingkai
                    Container(
                      width: 190,
                      height: 190,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppColors.border, width: 2),
                      ),
                      child: _imageBytes != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Image.memory(_imageBytes!,
                                  fit: BoxFit.cover),
                            )
                          : const Icon(Icons.checkroom_rounded, size: 60,
                              color: AppColors.textMuted),
                    ),

                    const SizedBox(height: 24),

                    // Progress ring
                    const Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 92,
                          height: 92,
                          child: CircularProgressIndicator(
                            strokeWidth: 7,
                            backgroundColor: AppColors.border,
                            valueColor: AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                          ),
                        ),
                        Text(
                          '...',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    const Text(
                      'Mendeteksi pakaian...',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Mohon tunggu sebentar',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
