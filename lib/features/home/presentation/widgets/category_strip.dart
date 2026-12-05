import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/menu_item.dart';

class CategoryStrip extends StatelessWidget {
  const CategoryStrip({
    required this.products,
    required this.selectedCategory,
    required this.onSelected,
    super.key,
  });

  final List<MenuItem> products;
  final MenuCategory? selectedCategory;
  final ValueChanged<MenuCategory?> onSelected;

  @override
  Widget build(BuildContext context) {
    final padding = AppBreakpoints.pagePadding(context);
    final categories = MenuCategory.values
        .where((category) => products.any((item) => item.category == category))
        .toList();

    return ColoredBox(
      color: const Color(0xFF1D1D1B),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: 10),
        child: MaxWidth(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _CategoryStamp(
                  label: 'OFFERS',
                  icon: Icons.local_offer_rounded,
                  selected: selectedCategory == null,
                  onTap: () => onSelected(null),
                ),
                for (final category in categories)
                  _CategoryStamp(
                    label: category.label.toUpperCase(),
                    icon: _iconFor(category),
                    selected: selectedCategory == category,
                    onTap: () => onSelected(category),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _iconFor(MenuCategory category) {
    switch (category) {
      case MenuCategory.beef:
        return Icons.lunch_dining_rounded;
      case MenuCategory.chicken:
        return Icons.set_meal_rounded;
      case MenuCategory.sides:
        return Icons.fastfood_rounded;
      case MenuCategory.desserts:
        return Icons.bakery_dining_rounded;
      case MenuCategory.drinks:
        return Icons.local_drink_rounded;
    }
  }
}

class _CategoryStamp extends StatelessWidget {
  const _CategoryStamp({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: selected ? AppColors.orange : AppColors.surface,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 0,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: SizedBox(
            width: 78,
            height: 78,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 21,
                  color: selected ? Colors.white : AppColors.ink,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.ink,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    height: 0.95,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
