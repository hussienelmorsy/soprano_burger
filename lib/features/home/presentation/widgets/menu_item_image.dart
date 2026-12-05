import 'package:flutter/material.dart';

import '../../domain/models/menu_item.dart';
import 'food_illustrations.dart';

class MenuItemImage extends StatelessWidget {
  const MenuItemImage({
    required this.item,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
    super.key,
  });

  final MenuItem item;
  final BoxFit fit;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final source = item.imageUrl.trim();

    if (source.isEmpty) {
      return MenuItemIllustration(item: item);
    }

    return ClipRRect(
      borderRadius: borderRadius,
      child: _ImageSource(
        source: source,
        fit: fit,
        fallback: MenuItemIllustration(item: item),
      ),
    );
  }
}

class _ImageSource extends StatelessWidget {
  const _ImageSource({
    required this.source,
    required this.fit,
    required this.fallback,
  });

  final String source;
  final BoxFit fit;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    if (_isNetworkSource(source)) {
      return Image.network(
        source,
        fit: fit,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return Image.asset(
      source,
      fit: fit,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  bool _isNetworkSource(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }
}
