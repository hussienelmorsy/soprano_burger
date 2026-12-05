import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/models/menu_item.dart';
import 'menu_item_image.dart';

class ProductCard extends StatelessWidget {
  const ProductCard({required this.item, required this.onAdd, super.key});

  final MenuItem item;
  final ValueChanged<MenuItem> onAdd;

  @override
  Widget build(BuildContext context) {
    final accent = Color(item.accentColorValue);
    final textTheme = Theme.of(context).textTheme;
    final textDirection = _isArabic(item.name)
        ? TextDirection.rtl
        : TextDirection.ltr;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          top: 54,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFF4F4F4),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 70, 16, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Directionality(
                    textDirection: textDirection,
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        item.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 7),
                  Directionality(
                    textDirection: textDirection,
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        item.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'EGP ${item.price}',
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const Spacer(),
                      IconButton.filled(
                        tooltip: 'Add ${item.name}',
                        onPressed: () => onAdd(item),
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          foregroundColor: Colors.white,
                          fixedSize: const Size(34, 34),
                        ),
                        iconSize: 18,
                        icon: const Icon(Icons.add_rounded),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 132,
            child: Stack(
              alignment: Alignment.center,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const SizedBox(width: 118, height: 118),
                ),
                SizedBox(
                  width: 128,
                  height: 120,
                  child: MenuItemImage(
                    item: item,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

bool _isArabic(String value) {
  return RegExp(r'[\u0600-\u06FF]').hasMatch(value);
}
