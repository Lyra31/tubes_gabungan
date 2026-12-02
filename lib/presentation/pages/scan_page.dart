import 'dart:async';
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

class _ScanPageState extends State<ScanPage> with SingleTickerProviderStateMixin {
  final _picker = ImagePicker();
  XFile? _selectedImage;
  Uint8List? _imageBytes;
  Timer? _progressTimer;
  double _scanProgress = 0.0;
  late final AnimationController _scanLineCtrl;

  @override
  void initState() {
    super.initState();
    _scanLineCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    );
    if (widget.initialSource != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _pickImage(widget.initialSource!);
      });
    }
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _scanLineCtrl.dispose();
    super.dispose();
  }

  void _startProgressSimulation() {
    _progressTimer?.cancel();
    setState(() => _scanProgress = 0.06);
    _scanLineCtrl.repeat(reverse: true);
    _progressTimer = Timer.periodic(const Duration(milliseconds: 90), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        if (_scanProgress < 0.45) {
          _scanProgress += 0.045;
        } else if (_scanProgress < 0.78) {
          _scanProgress += 0.025;
        } else if (_scanProgress < 0.94) {
          _scanProgress += 0.008;
        }
        if (_scanProgress > 0.94) _scanProgress = 0.94;
      });
    });
  }

  void _stopProgressSimulation() {
    _progressTimer?.cancel();
    _scanLineCtrl.stop();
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
    _startProgressSimulation();
    context.read<OutfitBloc>().add(ScanOutfitSubmitted(
      imageFile:    _selectedImage!,
      imageBytes:   _imageBytes,
      clothingType: widget.clothingType,
      gender:       widget.gender,
    ));
  }

  void _showMismatchDialog(String detailMessage) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFFFFF4E8),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.warning_amber_rounded,
                  size: 38, color: Color(0xFFD97706)),
            ),
            const SizedBox(height: 16),
            const Text(
              'Jenis Pakaian Tidak Sesuai',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              detailMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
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
                    Navigator.pop(context);
                  },
                  child: const Text('Ubah Kategori'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _pickImage(ImageSource.gallery);
                  },
                  child: const Text('Ganti Foto'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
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
          _stopProgressSimulation();
          final resolvedType = state.result.detectedShirt.detectedCategory ??
              (widget.clothingType.toLowerCase() == 'auto'
                  ? 'Atasan'
                  : widget.clothingType);
          Navigator.pushReplacement(
            ctx,
            MaterialPageRoute(
              builder: (_) => AnalisisWarnaPage(
                scanResult:      state.result,
                localImageBytes: state.localImageBytes,
                clothingType:    resolvedType,
                onScanDone:      widget.onScanDone,
                onFavoriteToggle:widget.onFavoriteToggle,
                isFavorite:      widget.isFavorite,
                onOpenFavorit:   widget.onOpenFavorit,
              ),
            ),
          );
        } else if (state is OutfitScanFailure) {
          _stopProgressSimulation();
          // Cek apakah error karena kategori tidak sesuai atau pakaian tidak terdeteksi
          final msg = state.errorMessage.toLowerCase();
          final isMismatch = msg.contains('terdeteksi sebagai') ||
              msg.contains('kategori');
          final isNotDetected = msg.contains('tidak terdeteksi') ||
              msg.contains('not detected') ||
              msg.contains('no clothing') ||
              msg.contains('no garment') ||
              msg.contains('yolo');
          if (isMismatch) {
            _showMismatchDialog(state.errorMessage);
          } else if (isNotDetected) {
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
            title: Text(
              widget.clothingType.toLowerCase() == 'auto'
                  ? 'Scan Otomatis (${widget.gender})'
                  : 'Scan ${widget.clothingType} (${widget.gender})',
            ),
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
    final pct = (_scanProgress * 100).round().clamp(1, 99);
    final String stageTitle;
    final int stepNumber;
    if (_scanProgress < 0.30) {
      stageTitle = 'Mendeteksi area pakaian...';
      stepNumber = 1;
    } else if (_scanProgress < 0.62) {
      stageTitle = 'Mengekstrak warna dominan...';
      stepNumber = 2;
    } else if (_scanProgress < 0.85) {
      stageTitle = 'Menghitung harmoni warna...';
      stepNumber = 3;
    } else {
      stageTitle = 'Menyiapkan rekomendasi terbaik...';
      stepNumber = 4;
    }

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
                    // Foto preview dalam bingkai + animasi garis scan
                    Container(
                      width: 196,
                      height: 196,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                            color: AppColors.peach, width: 2.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.peach.withAlpha(80),
                            blurRadius: 18,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_imageBytes != null)
                              Image.memory(_imageBytes!, fit: BoxFit.cover)
                            else
                              const Icon(Icons.checkroom_rounded,
                                  size: 60, color: AppColors.textMuted),
                            AnimatedBuilder(
                              animation: _scanLineCtrl,
                              builder: (_, __) => Positioned(
                                top: _scanLineCtrl.value * 184,
                                left: 0,
                                right: 0,
                                child: Container(
                                  height: 3,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.accent.withAlpha(0),
                                        AppColors.accent,
                                        AppColors.accent.withAlpha(0),
                                      ],
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.accent.withAlpha(140),
                                        blurRadius: 10,
                                        spreadRadius: 1,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 26),

                    // Progress ring dengan persentase
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 96,
                          height: 96,
                          child: CircularProgressIndicator(
                            value: _scanProgress,
                            strokeWidth: 7,
                            strokeCap: StrokeCap.round,
                            backgroundColor: AppColors.peachLight,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.primary),
                          ),
                        ),
                        Text(
                          '$pct%',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                    Text(
                      stageTitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tahap $stepNumber dari 4 • Mohon tunggu sebentar',
                      style: const TextStyle(
                        fontSize: 12.5,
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
