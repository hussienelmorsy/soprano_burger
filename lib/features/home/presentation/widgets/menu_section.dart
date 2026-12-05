import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/models/menu_item.dart';
import '../../domain/models/offer.dart';
import 'category_strip.dart';
import 'offer_banner.dart';
import 'product_card.dart';

class MenuSection extends StatefulWidget {
  const MenuSection({
    required this.offersKey,
    required this.products,
    required this.offers,
    required this.onAddToCart,
    required this.onViewFullMenu,
    super.key,
  });

  final GlobalKey offersKey;
  final List<MenuItem> products;
  final List<Offer> offers;
  final ValueChanged<MenuItem> onAddToCart;
  final VoidCallback onViewFullMenu;

  @override
  State<MenuSection> createState() => _MenuSectionState();
}

class _MenuSectionState extends State<MenuSection> {
  MenuCategory? _selectedCategory;
  bool _showAllProducts = false;

  List<MenuItem> get _visibleItems {
    if (_showAllProducts) {
      return widget.products;
    }

    if (_selectedCategory == null) {
      return widget.products
          .where(
            (item) => item.isTopSelling || item.category == MenuCategory.sides,
          )
          .toList();
    }

    return widget.products
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final padding = AppBreakpoints.pagePadding(context);

    return ColoredBox(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CategoryStrip(
            products: widget.products,
            selectedCategory: _selectedCategory,
            onSelected: (category) {
              setState(() {
                _selectedCategory = category;
                _showAllProducts = false;
              });
            },
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(padding, 18, padding, 22),
            child: MaxWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionTitle(key: widget.offersKey, title: 'HOT OFFERS'),
                  const SizedBox(height: 10),
                  _HotOffersRow(offers: widget.offers),
                  const SizedBox(height: 48),
                  Text(
                    _showAllProducts
                        ? 'FULL MENU'
                        : _selectedCategory == null
                        ? 'TOP SELLING'
                        : '${_selectedCategory!.label.toUpperCase()} MENU',
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _ResponsiveProductGrid(
                    items: _visibleItems,
                    onAddToCart: widget.onAddToCart,
                    onViewFullMenu: () {
                      setState(() {
                        _selectedCategory = null;
                        _showAllProducts = true;
                      });
                      widget.onViewFullMenu();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.orange,
        fontWeight: FontWeight.w900,
        fontSize: 18,
      ),
    );
  }
}

class _HotOffersRow extends StatelessWidget {
  const _HotOffersRow({required this.offers});

  final List<Offer> offers;

  @override
  Widget build(BuildContext context) {
    final visibleOffers = offers.take(4).toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < visibleOffers.length; i++) ...[
            OfferBanner(offer: visibleOffers[i], index: i),
            if (i != visibleOffers.length - 1) const SizedBox(width: 10),
          ],
        ],
      ),
    );
  }
}

class _ResponsiveProductGrid extends StatelessWidget {
  const _ResponsiveProductGrid({
    required this.items,
    required this.onAddToCart,
    required this.onViewFullMenu,
  });

  final List<MenuItem> items;
  final ValueChanged<MenuItem> onAddToCart;
  final VoidCallback onViewFullMenu;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final crossAxisCount = width >= 980 ? 4 : (width >= 640 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length + 1,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 18,
            mainAxisSpacing: 54,
            mainAxisExtent: 270,
          ),
          itemBuilder: (context, index) {
            if (index == items.length) {
              return _ViewMenuCard(onTap: onViewFullMenu);
            }

            return ProductCard(item: items[index], onAdd: onAddToCart);
          },
        );
      },
    );
  }
}

class _ViewMenuCard extends StatelessWidget {
  const _ViewMenuCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 54),
      child: Material(
        color: const Color(0xFFF4F4F4),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: const Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'View Full Menu',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, color: AppColors.ink),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
