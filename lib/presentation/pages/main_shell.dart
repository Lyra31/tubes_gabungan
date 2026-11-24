import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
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

  final List<FavoriteItem> _favorites = [];
  final List<OutfitHistory> _history = [];

  void _switchToTab(int index) {
    setState(() => _currentIndex = index);
  }

  void _addFavorite(FavoriteItem item) {
    setState(() {
      final exists = _favorites.any((f) => f.productId == item.productId);
      if (!exists) _favorites.add(item);
    });
  }

  void _removeFavorite(int productId) {
    setState(() {
      _favorites.removeWhere((f) => f.productId == productId);
    });
  }

  void _addHistory(OutfitHistory item) {
    setState(() => _history.insert(0, item));
  }

  void _handleLogout() {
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
      RiwayatPage(history: _history),
      ProfilPage(
        onLogout: _handleLogout,
        user: widget.user,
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
