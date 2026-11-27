import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/warm_background.dart';
import '../../data/models/user_model.dart';

class ProfilPage extends StatelessWidget {
  final VoidCallback onLogout;
  final UserModel? user;
  final int favoriteCount;
  final int historyCount;
  final void Function(UserModel updated)? onUserUpdated;
  final Future<void> Function()? onClearFavorites;
  final Future<void> Function()? onClearHistories;

  const ProfilPage({
    super.key,
    required this.onLogout,
    this.user,
    this.favoriteCount = 0,
    this.historyCount = 0,
    this.onUserUpdated,
    this.onClearFavorites,
    this.onClearHistories,
  });

  String _formatAvatarUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    var formatted = url;
    if (formatted.contains('localhost:8000')) {
      formatted =
          formatted.replaceAll('http://localhost:8000', ApiEndpoints.baseStorageUrl);
    }
    if (formatted.contains('127.0.0.1:8000')) {
      formatted = formatted.replaceAll(
          'http://127.0.0.1:8000', ApiEndpoints.baseStorageUrl);
    }
    if (formatted.startsWith('/')) {
      return '${ApiEndpoints.baseStorageUrl}$formatted';
    }
    return formatted;
  }

  Widget _buildAvatarCircle(String displayName, String avatarUrl,
      {double size = 100}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.peachLight,
        boxShadow: [
          BoxShadow(
            color: AppColors.peach.withAlpha(80),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl.isNotEmpty
          ? CachedNetworkImage(
              imageUrl: avatarUrl,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => _initialAvatar(displayName, size),
            )
          : _initialAvatar(displayName, size),
    );
  }

  Widget _initialAvatar(String displayName, double size) {
    return Center(
      child: displayName.isNotEmpty
          ? Text(
              displayName[0].toUpperCase(),
              style: TextStyle(
                fontSize: size * 0.4,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            )
          : Icon(
              Icons.person_rounded,
              size: size * 0.56,
              color: AppColors.peach,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final displayName =
        (user?.name.isNotEmpty ?? false) ? user!.name : 'Pengguna OutfitKu';
    final displayEmail =
        (user?.email.isNotEmpty ?? false) ? user!.email : 'user@outfitku.id';
    final avatarUrl = _formatAvatarUrl(user?.avatarUrl);

    return WarmBackground(
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header title
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Profil',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.navy,
                        ),
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Avatar section (bisa diklik untuk Pasang / Lepas Foto & Edit Profil)
              Center(
                child: GestureDetector(
                  onTap: () => _showEditProfileSheet(context),
                  child: Stack(
                    children: [
                      _buildAvatarCircle(displayName, avatarUrl, size: 100),
                      // Edit pencil badge
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.navy,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Name & email
              Text(
                displayName,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.navy,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                displayEmail,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: 28),

              // Menu list
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildMenuCard(
                      context,
                      icon: Icons.settings_rounded,
                      label: 'Pengaturan Aplikasi',
                      onTap: () => _showSettingsSheet(context),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context,
                      icon: Icons.info_rounded,
                      label: 'Tentang Aplikasi',
                      onTap: () => _showAboutSheet(context),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context,
                      icon: Icons.help_rounded,
                      label: 'Bantuan',
                      onTap: () => _showHelpSheet(context),
                    ),
                    const SizedBox(height: 12),
                    _buildMenuCard(
                      context,
                      icon: Icons.logout_rounded,
                      label: 'Keluar',
                      isDestructive: true,
                      onTap: () => _confirmLogout(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              // App version footer
              Text(
                'OutfitKu v1.0.0',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withAlpha(150),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Your Style, Your Combination ✨',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary.withAlpha(120),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final color = isDestructive ? AppColors.heartRed : AppColors.navy;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.cardWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withAlpha(12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withAlpha(isDestructive ? 20 : 15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? AppColors.heartRed : AppColors.navy,
                    ),
              ),
            ),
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

  // ── 1. Edit Profil + Pasang/Lepas Foto (Simpan ke Database Laravel) ─────
  void _showEditProfileSheet(BuildContext context) {
    final nameCtrl = TextEditingController(text: user?.name ?? '');
    final passCtrl = TextEditingController();
    final picker = ImagePicker();
    bool isSaving = false;
    bool isUploadingPhoto = false;
    String? currentAvatarUrl = user?.avatarUrl;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final formattedAvatar = _formatAvatarUrl(currentAvatarUrl);
            final displayName = (nameCtrl.text.trim().isNotEmpty)
                ? nameCtrl.text.trim()
                : (user?.name ?? 'U');

            Future<void> pickAndUpload(ImageSource source) async {
              try {
                final file = await picker.pickImage(
                  source: source,
                  maxWidth: 800,
                  imageQuality: 85,
                );
                if (file == null) return;
                final bytes = await file.readAsBytes();
                setSheetState(() => isUploadingPhoto = true);

                final formData = FormData.fromMap({
                  'avatar': MultipartFile.fromBytes(
                    bytes,
                    filename: file.name.isNotEmpty ? file.name : 'avatar.jpg',
                  ),
                });

                final res = await ApiClient().dio.post(
                  ApiEndpoints.profileAvatar,
                  data: formData,
                );

                final uData =
                    Map<String, dynamic>.from(res.data['user'] as Map);
                uData['token'] = user?.token;
                final updated = UserModel.fromJson(uData);
                onUserUpdated?.call(updated);

                setSheetState(() {
                  isUploadingPhoto = false;
                  currentAvatarUrl = updated.avatarUrl;
                });
                if (context.mounted) {
                  _toast(context, 'Foto profil berhasil dipasang ✨');
                }
              } catch (e) {
                setSheetState(() => isUploadingPhoto = false);
                if (context.mounted) {
                  _toast(context, 'Gagal mengunggah foto profil', isError: true);
                }
              }
            }

            Future<void> removePhoto() async {
              setSheetState(() => isUploadingPhoto = true);
              try {
                final res =
                    await ApiClient().dio.delete(ApiEndpoints.profileAvatar);
                final uData =
                    Map<String, dynamic>.from(res.data['user'] as Map);
                uData['token'] = user?.token;
                final updated = UserModel.fromJson(uData);
                onUserUpdated?.call(updated);

                setSheetState(() {
                  isUploadingPhoto = false;
                  currentAvatarUrl = null;
                });
                if (context.mounted) {
                  _toast(context, 'Foto profil telah dilepas');
                }
              } catch (_) {
                setSheetState(() => isUploadingPhoto = false);
                if (context.mounted) {
                  _toast(context, 'Gagal melepas foto profil', isError: true);
                }
              }
            }

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                16,
                24,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Edit Profil',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user?.email ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Preview & kontrol Pasang / Lepas Foto Profil
                  Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        _buildAvatarCircle(displayName, formattedAvatar,
                            size: 88),
                        if (isUploadingPhoto)
                          Container(
                            width: 88,
                            height: 88,
                            decoration: const BoxDecoration(
                              color: Colors.black38,
                              shape: BoxShape.circle,
                            ),
                            child: const Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: isUploadingPhoto
                            ? null
                            : () => pickAndUpload(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined,
                            size: 16),
                        label: Text(
                            formattedAvatar.isEmpty ? 'Pasang Foto' : 'Galeri'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: isUploadingPhoto
                            ? null
                            : () => pickAndUpload(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined, size: 16),
                        label: const Text('Kamera'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                        ),
                      ),
                      if (formattedAvatar.isNotEmpty) ...[
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: isUploadingPhoto ? null : removePhoto,
                          icon: const Icon(Icons.delete_outline_rounded,
                              size: 16, color: AppColors.heartRed),
                          label: const Text('Lepas'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.heartRed,
                            side: const BorderSide(color: AppColors.heartRed),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            minimumSize: Size.zero,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),

                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passCtrl,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password Baru (opsional, min. 6 karakter)',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (isSaving || isUploadingPhoto)
                          ? null
                          : () async {
                              final newName = nameCtrl.text.trim();
                              final newPass = passCtrl.text;
                              if (newName.isEmpty) {
                                _toast(context, 'Nama tidak boleh kosong',
                                    isError: true);
                                return;
                              }
                              if (newPass.isNotEmpty && newPass.length < 6) {
                                _toast(context, 'Password minimal 6 karakter',
                                    isError: true);
                                return;
                              }
                              setSheetState(() => isSaving = true);
                              try {
                                final res = await ApiClient().dio.put(
                                  ApiEndpoints.profile,
                                  data: {
                                    'name': newName,
                                    if (newPass.isNotEmpty) 'password': newPass,
                                  },
                                );
                                final uData = Map<String, dynamic>.from(
                                    res.data['user'] as Map);
                                uData['token'] = user?.token;
                                final updated = UserModel.fromJson(uData);
                                onUserUpdated?.call(updated);
                                if (ctx.mounted) Navigator.pop(ctx);
                                if (context.mounted) {
                                  _toast(
                                      context, 'Profil berhasil diperbarui ✨');
                                }
                              } on DioException catch (e) {
                                setSheetState(() => isSaving = false);
                                final msg = e.response?.data?['message']
                                        ?.toString() ??
                                    'Gagal memperbarui profil';
                                if (context.mounted) {
                                  _toast(context, msg, isError: true);
                                }
                              }
                            },
                      child: isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Simpan Perubahan'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ── 2. Pengaturan Aplikasi ──────────────────────────────────────────────
  void _showSettingsSheet(BuildContext context) {
    String? serverStatus;
    bool checkingServer = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            Future<void> checkServer() async {
              setSheetState(() {
                checkingServer = true;
                serverStatus = null;
              });
              try {
                final res = await ApiClient().dio.get(ApiEndpoints.products);
                final total = res.data?['total'] ?? 0;
                setSheetState(() {
                  checkingServer = false;
                  serverStatus =
                      'Terhubung • $total Produk Dataset Myntra Aktif ✅';
                });
              } catch (_) {
                setSheetState(() {
                  checkingServer = false;
                  serverStatus =
                      'Tidak terhubung ke server Laravel (cek php artisan serve)';
                });
              }
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Pengaturan Aplikasi',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Ringkasan data user
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                '$favoriteCount',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.heartRed,
                                ),
                              ),
                              const Text('Favorit Tersimpan',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                        Container(
                            width: 1, height: 32, color: AppColors.border),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                '$historyCount',
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const Text('Riwayat Scan',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Cek status server AI
                  _settingsTile(
                    icon: Icons.cloud_done_rounded,
                    iconColor: AppColors.success,
                    title: 'Status Server AI & Dataset',
                    subtitle: serverStatus ?? 'Ketuk untuk cek koneksi backend',
                    trailing: checkingServer
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded,
                            color: AppColors.navy),
                    onTap: checkingServer ? null : checkServer,
                  ),
                  const SizedBox(height: 10),

                  // Bersihkan Riwayat
                  _settingsTile(
                    icon: Icons.delete_sweep_rounded,
                    iconColor: AppColors.accent,
                    title: 'Bersihkan Semua Riwayat Scan',
                    subtitle: 'Hapus permanen riwayat scan akun ini',
                    onTap: historyCount == 0
                        ? null
                        : () async {
                            final ok = await _confirmAction(
                              ctx,
                              'Hapus Semua Riwayat?',
                              'Semua $historyCount riwayat scan akan dihapus dari database.',
                            );
                            if (ok == true) {
                              await onClearHistories?.call();
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                _toast(context, 'Semua riwayat telah dihapus');
                              }
                            }
                          },
                  ),
                  const SizedBox(height: 10),

                  // Bersihkan Favorit
                  _settingsTile(
                    icon: Icons.heart_broken_rounded,
                    iconColor: AppColors.heartRed,
                    title: 'Bersihkan Semua Favorit',
                    subtitle: 'Hapus permanen daftar favorit akun ini',
                    onTap: favoriteCount == 0
                        ? null
                        : () async {
                            final ok = await _confirmAction(
                              ctx,
                              'Hapus Semua Favorit?',
                              'Semua $favoriteCount item favorit akan dihapus dari database.',
                            );
                            if (ok == true) {
                              await onClearFavorites?.call();
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                _toast(context, 'Semua favorit telah dihapus');
                              }
                            }
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _settingsTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    final disabled = onTap == null && trailing == null;
    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: disabled ? 0.5 : 1,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withAlpha(25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }

  // ── 3. Tentang Aplikasi (User-Focused & Elegan) ─────────────────────────
  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.72,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Brand Header Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.navy,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withAlpha(45),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: AppColors.peachLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.checkroom_rounded,
                      color: AppColors.navy,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'OutfitKu',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your Style, Your Combination',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.peach,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'Versi 1.0.0',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            const Text(
              'Asisten gaya pribadi yang membantu kamu tampil percaya diri setiap hari lewat padu padan warna pakaian yang harmonis, rapi, dan effortless.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.55,
              ),
            ),
            const SizedBox(height: 20),

            _aboutRow(
              Icons.auto_awesome_rounded,
              'Padu Padan Personal',
              'Cukup foto atasan atau bawahanmu, OutfitKu langsung carikan pasangan warna yang paling serasi.',
            ),
            _aboutRow(
              Icons.palette_rounded,
              'Kurasi Harmoni Warna',
              'Rekomendasi palet warna elegan mulai dari gaya netral klasik, senada, hingga kontras modern.',
            ),
            _aboutRow(
              Icons.favorite_rounded,
              'Lemari Favorit Pribadi',
              'Simpan kombinasi outfit kesukaanmu agar siap menginspirasi penampilanmu kapan saja.',
            ),
            _aboutRow(
              Icons.history_rounded,
              'Jejak Gaya Harian',
              'Semua hasil analisis warna tersimpan rapi sehingga bisa dilihat kembali tanpa perlu memotret ulang.',
            ),
            const SizedBox(height: 12),

            const Center(
              child: Text(
                '© 2026 OutfitKu • support@outfitku.id',
                style: TextStyle(
                  fontSize: 11.5,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _aboutRow(IconData icon, String title, String desc) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.peachLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColors.navy, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy)),
                const SizedBox(height: 3),
                Text(desc,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.45)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. Bantuan / FAQ ────────────────────────────────────────────────────
  void _showHelpSheet(BuildContext context) {
    final faqs = [
      (
        'Bagaimana cara scan pakaian?',
        'Di Beranda, tekan banner "Scan Pakaian", lalu pilih jenis pakaian (Atasan atau Bawahan). Ambil foto langsung dari kamera atau pilih dari galeri, lalu tekan "Analisis Warna Sekarang".'
      ),
      (
        'Tips agar warna terdeteksi akurat?',
        'Gunakan pencahayaan yang terang dan merata, hindari bayangan gelap, serta usahakan pakaian memenuhi bagian tengah frame agar K-Means membaca warna asli kain.'
      ),
      (
        'Apa arti persentase kecocokan (%)?',
        'Skor kecocokan dihitung dari jarak warna Delta-E pada ruang warna CIELAB terhadap target Harmoni Warna (Komplementer, Analogous, Monokromatik, atau Netral).'
      ),
      (
        'Bagaimana cara menyimpan Favorit & Riwayat?',
        'Setiap hasil scan otomatis tersimpan ke tab Riwayat dan bisa dibuka kembali kapan saja. Untuk menyimpan item rekomendasi tertentu, tekan ikon hati (❤️) pada kartu rekomendasi atau tombol Favorit di bawah.'
      ),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.85,
        minChildSize: 0.4,
        expand: false,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Pusat Bantuan (FAQ)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            ...faqs.map(
              (f) => Container(
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                child: ExpansionTile(
                  shape: const Border(),
                  title: Text(
                    f.$1,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      child: Text(
                        f.$2,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _confirmAction(
      BuildContext context, String title, String content) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: AppColors.navy)),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.heartRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  void _toast(BuildContext context, String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppColors.error : AppColors.navy,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Keluar',
            style:
                TextStyle(fontWeight: FontWeight.bold, color: AppColors.navy)),
        content: const Text('Apakah kamu yakin ingin keluar dari OutfitKu?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.heartRed,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(context);
              onLogout();
            },
            child: const Text('Keluar',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
