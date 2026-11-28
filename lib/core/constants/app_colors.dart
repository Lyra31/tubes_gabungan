import 'package:flutter/material.dart';

class AppColors {
  // Brand Warm Coksu Terang & Soft Pink-Peach (Cerah & Anti-Silau)
  static const Color background   = Color(0xFFFAF0E6); // Latar utama coksu terang lembut
  static const Color surface      = Color(0xFFFFF8F3); // Kartu cream-blush cerah (anti-silau)
  static const Color surfaceWarm  = Color(0xFFF6E6DA); // Panel coksu susu cerah
  static const Color cardWhite    = Color(0xFFFFF8F3); // Alias untuk surface

  // Warna badge/accent coksu & pink-peach lembut
  static const Color peach        = Color(0xFFFAD4C6); // Pink-peach lembut cerah
  static const Color peachLight   = Color(0xFFFFEFE9); // Blush-cream sangat terang
  static const Color peachDark    = Color(0xFFF2C0AE); // Rose-peach hangat

  // Navy (alias primary, lebih eksplisit)
  static const Color navy         = Color(0xFF1E2D3D); // Navy gelap

  // Teks & Primary Dark (tombol utama)
  static const Color primary      = Color(0xFF1E2D3D); // Navy gelap untuk tombol
  static const Color primaryDark  = Color(0xFF111827);

  // Accent & Secondary
  static const Color accent       = Color(0xFFD4875E); // Cokelat oranye hangat
  static const Color accentLight  = Color(0xFFF0D5C0);

  // Semantic Colors
  static const Color success      = Color(0xFF4CAF7D);
  static const Color warning      = Color(0xFFF59E0B);
  static const Color error        = Color(0xFFEF4444);
  static const Color heart        = Color(0xFFE25555);
  static const Color heartRed     = Color(0xFFE25555); // Alias heart

  // Text Colors
  static const Color textPrimary   = Color(0xFF1E2D3D);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted     = Color(0xFFADB5BD);
  static const Color textOnDark    = Color(0xFFFFFFFF);

  // Border
  static const Color border        = Color(0xFFF0DFD5);
  static const Color borderLight   = Color(0xFFF7ECE5);

  // Helper: konversi hex string ke Color
  static Color fromHex(String hexString) {
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return Colors.grey;
    }
  }

  // Menentukan apakah teks harus hitam/putih agar kontras dengan background
  static Color getContrastTextColor(Color bg) =>
      bg.computeLuminance() > 0.5 ? textPrimary : textOnDark;
}
