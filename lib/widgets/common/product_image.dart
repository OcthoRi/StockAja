import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String? imageAsset;
  final IconData icon;
  final double height;
  final double? width;
  final double radius;
  final Color? backgroundColor;
  final Color? iconColor;
  final bool dimmed;

  const ProductImage({
    super.key,
    required this.icon,
    this.imageAsset,
    this.height = 48,
    this.width,
    this.radius = 14,
    this.backgroundColor,
    this.iconColor,
    this.dimmed = false,
  });

  Widget buildFallback(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: backgroundColor ?? scheme.primaryContainer,
      child: Center(
        child: Icon(
          icon,
          size: height * 0.5,
          color: iconColor ?? scheme.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final asset = imageAsset;
    Widget content;
    if (asset != null && asset.isNotEmpty) {
      content = Image.asset(
        asset,
        fit: BoxFit.cover,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) => buildFallback(context),
      );
      if (dimmed) content = Opacity(opacity: 0.45, child: content);
    } else {
      content = buildFallback(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: width ?? height, height: height, child: content),
    );
  }
}