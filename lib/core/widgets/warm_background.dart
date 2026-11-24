import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Dekorasi blob/bulat lembut (elemen organik khas di mockup)
class BlobDecoration extends StatelessWidget {
  final double size;
  final Color color;
  final Alignment alignment;

  const BlobDecoration({
    super.key,
    this.size = 180,
    this.color = AppColors.peach,
    this.alignment = Alignment.topRight,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color.withOpacity(0.45),
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

/// Widget dekorasi latar belakang khas warm beige + blob
class WarmBackground extends StatelessWidget {
  final Widget child;
  final bool showTopBlob;
  final bool showBottomBlob;

  const WarmBackground({
    super.key,
    required this.child,
    this.showTopBlob = true,
    this.showBottomBlob = true,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(color: AppColors.background),
        if (showTopBlob)
          Positioned(
            top: -60,
            right: -60,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: AppColors.peach.withOpacity(0.4),
                shape: BoxShape.circle,
              ),
            ),
          ),
        if (showBottomBlob)
          Positioned(
            bottom: -80,
            left: -50,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                color: AppColors.peachDark.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),
        child,
      ],
    );
  }
}
