import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/models/offer.dart';
import 'menu_item_image.dart';

class OfferBanner extends StatelessWidget {
  const OfferBanner({required this.offer, required this.index, super.key});

  final Offer offer;
  final int index;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 640;
    final item = offer.product;
    final title = offer.headline.isEmpty
        ? _titles[index % _titles.length]
        : offer.headline;

    return SizedBox(
      width: compact ? 280 : 330,
      height: 176,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: DecoratedBox(
          decoration: const BoxDecoration(color: AppColors.orange),
          child: Stack(
            children: [
              Positioned(
                right: -38,
                top: -28,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.94),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SizedBox(
                    width: 176,
                    height: 176,
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: MenuItemImage(
                        item: item,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: compact ? 132 : 150,
                      child: Text(
                        _formatTitle(title),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.w900,
                          height: 0.9,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${offer.price} EGP',
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.name.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: _isArabic(item.name)
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static const _titles = [
    'PLAY\nN BITE',
    'MIX N\nMATCH',
    'BUFF\nONE',
    'BOLD\nCOMBO',
  ];
}

String _formatTitle(String title) {
  final normalized = title.trim().replaceAll(RegExp(r'\s+'), ' ');
  final words = normalized.split(' ');

  if (words.length <= 1) {
    return normalized;
  }

  final first = words.take((words.length / 2).ceil()).join(' ');
  final second = words.skip((words.length / 2).ceil()).join(' ');
  return '$first\n$second';
}

bool _isArabic(String value) {
  return RegExp(r'[\u0600-\u06FF]').hasMatch(value);
}
