import 'package:flutter/material.dart';
import '../../core/constants/api_endpoints.dart';
import '../../core/constants/app_colors.dart';
import '../../core/network/api_client.dart';
import '../../data/models/user_model.dart';
import '../../data/models/wardrobe_models.dart';
import 'home_page.dart';
import 'favorit_page.dart';
import 'riwayat_page.dart';
import 'profil_page.dart';
import 'login_page.dart';

class MainShell extends StatefulWidget {
  final UserModel? user;
  const MainShell({super.key, this.user});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  UserModel? _currentUser;

  final List<FavoriteItem> _favorites = [];
  final List<OutfitHistory> _history = [];

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    _loadFavorites();
    _loadHistories();
  }

  Future<void> _loadFavorites() async {
    try {
      final res = await ApiClient().dio.get(ApiEndpoints.favorites);
      final data = res.data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        final loaded = (data['data'] as List)
            .map((e) => FavoriteItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (mounted) {
          setState(() {
            _favorites
              ..clear()
              ..addAll(loaded);
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _loadHistories() async {
    try {
      final res = await ApiClient().dio.get(ApiEndpoints.histories);
      final data = res.data;
      if (data is Map<String, dynamic> && data['data'] is List) {
        final loaded = (data['data'] as List)
            .map((e) => OutfitHistory.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        if (mounted) {
          setState(() {
            _history
              ..clear()
              ..addAll(loaded);
          });
        }
      }
    } catch (_) {}
  }

  void _switchToTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _addFavorite(FavoriteItem item) {
    setState(() {
      final exists = _favorites.any((f) => f.productId == item.productId);
      if (!exists) _favorites.insert(0, item);
    });
    _syncAddFavorite(item);
  }

  Future<void> _syncAddFavorite(FavoriteItem item) async {
    try {
      await ApiClient().dio.post(
        ApiEndpoints.favorites,
        data: {
          'product_id': item.productId,
          'clothing_type': item.clothingType,
          'detected_color': item.detectedColor,
          'detected_hex': item.detectedHex,
          'harmony_label': item.recommendation.harmonyLabel,
          'match_percentage': item.recommendation.matchPercentage,
        },
      );
    } catch (_) {}
  }

  void _removeFavorite(int productId) {
    setState(() {
      _favorites.removeWhere((f) => f.productId == productId);
    });
    _syncRemoveFavorite(productId);
  }

  Future<void> _syncRemoveFavorite(int productId) async {
    try {
      await ApiClient().dio.delete('${ApiEndpoints.favorites}/$productId');
    } catch (_) {}
  }

  void _addHistory(OutfitHistory item) {
    setState(() => _history.insert(0, item));
    _syncAddHistory(item);
  }

  Future<void> _syncAddHistory(OutfitHistory item) async {
    try {
      final res = await ApiClient().dio.post(
        ApiEndpoints.histories,
        data: {
          'clothing_type': item.clothingType,
          'detected_color': item.detectedColor,
          'detected_hex': item.detectedHex,
          'harmony_type': item.harmonyType,
          'preview_image_url': item.previewImageUrl,
          'scan_result': item.result.toJson(),
        },
      );
      final data = res.data;
      if (data is Map<String, dynamic> && data['data'] is Map) {
        final serverId = data['data']['id']?.toString();
        if (serverId != null && mounted) {
          setState(() {
            final idx = _history.indexWhere((h) => h.id == item.id);
            if (idx != -1) {
              _history[idx] = OutfitHistory(
                id: serverId,
                scannedAt: item.scannedAt,
                clothingType: item.clothingType,
                detectedColor: item.detectedColor,
                detectedHex: item.detectedHex,
                harmonyType: item.harmonyType,
                previewImageUrl: item.previewImageUrl,
                localImageBytes: item.localImageBytes,
                result: item.result,
              );
            }
          });
        }
      }
    } catch (_) {}
  }

  void _removeHistory(String id) {
    setState(() {
      _history.removeWhere((h) => h.id == id);
    });
    _syncRemoveHistory(id);
  }

  Future<void> _syncRemoveHistory(String id) async {
    try {
      await ApiClient().dio.delete('${ApiEndpoints.histories}/$id');
    } catch (_) {}
  }

  void _toggleFavorite(FavoriteItem item, bool add) {
    if (add) {
      _addFavorite(item);
    } else {
      _removeFavorite(item.productId);
    }
  }

  bool _isFavorite(int productId) =>
      _favorites.any((f) => f.productId == productId);

  Future<void> _clearAllFavorites() async {
    setState(() => _favorites.clear());
    try {
      await ApiClient().dio.delete(ApiEndpoints.favorites);
    } catch (_) {}
  }

  Future<void> _clearAllHistories() async {
    setState(() => _history.clear());
    try {
      await ApiClient().dio.delete(ApiEndpoints.histories);
    } catch (_) {}
  }

  Future<void> _handleLogout() async {
    try {
      await ApiClient().dio.post(ApiEndpoints.logout);
    } catch (_) {}
    ApiClient().clearToken();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(
        onSwitchTab: _switchToTab,
        onAddHistory: _addHistory,
        onAddFavorite: _addFavorite,
        onRemoveFavorite: _removeFavorite,
        favorites: _favorites,
      ),
      FavoritPage(
        favorites: _favorites,
        onRemove: _removeFavorite,
      ),
      RiwayatPage(
        history: _history,
        onDelete: _removeHistory,
        onFavoriteToggle: _toggleFavorite,
        isFavorite: _isFavorite,
        onOpenFavorit: () => _switchToTab(1),
      ),
      ProfilPage(
        onLogout: _handleLogout,
        user: _currentUser,
        favoriteCount: _favorites.length,
        historyCount: _history.length,
        onUserUpdated: (updated) {
          setState(() => _currentUser = updated);
        },
        onClearFavorites: _clearAllFavorites,
        onClearHistories: _clearAllHistories,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    const items = [
      {'icon': Icons.home_rounded, 'label': 'Beranda'},
      {'icon': Icons.favorite_rounded, 'label': 'Favorit'},
      {'icon': Icons.history_rounded, 'label': 'Riwayat'},
      {'icon': Icons.person_rounded, 'label': 'Profil'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withAlpha(20),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (i) {
              final isActive = _currentIndex == i;
              final icon = items[i]['icon'] as IconData;
              final label = items[i]['label'] as String;

              return GestureDetector(
                onTap: () => _switchToTab(i),
                behavior: HitTestBehavior.opaque,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.navy.withAlpha(15)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        color: isActive
                            ? AppColors.navy
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isActive
                              ? AppColors.navy
                              : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
