import 'package:flutter/material.dart';

import '../../../../core/constants/brand_assets.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';

class BrandNavBar extends StatelessWidget {
  const BrandNavBar({
    required this.onMenuTap,
    required this.onOffersTap,
    required this.onBranchesTap,
    required this.onCartTap,
    required this.onLocationTap,
    required this.onLanguageTap,
    required this.onAccountTap,
    required this.onOwnerTap,
    required this.cartCount,
    required this.locationLabel,
    super.key,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onOffersTap;
  final VoidCallback onBranchesTap;
  final VoidCallback onCartTap;
  final VoidCallback onLocationTap;
  final VoidCallback onLanguageTap;
  final VoidCallback onAccountTap;
  final VoidCallback onOwnerTap;
  final int cartCount;
  final String locationLabel;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 1120;
    final padding = AppBreakpoints.pagePadding(context);

    return ColoredBox(
      color: AppColors.ink,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(padding, 12, padding, 8),
            child: MaxWidth(
              child: compact
                  ? _MobileHeader(
                      onMenuTap: () => _openMobileMenu(context),
                      onCartTap: onCartTap,
                    )
                  : _DesktopHeader(
                      onMenuTap: onMenuTap,
                      onOffersTap: onOffersTap,
                      onCartTap: onCartTap,
                      onLanguageTap: onLanguageTap,
                      onAccountTap: onAccountTap,
                      onOwnerTap: onOwnerTap,
                      cartCount: cartCount,
                    ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: MaxWidth(
              child: InkWell(
                onTap: onLocationTap,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 9),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.edit_location_alt,
                        size: 17,
                        color: Colors.white,
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Delivery to $locationLabel',
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.keyboard_arrow_down, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Divider(height: 3, thickness: 3, color: AppColors.orange),
        ],
      ),
    );
  }

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.surface,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _MobileMenuTile(
                  icon: Icons.restaurant_menu_rounded,
                  label: 'Menu',
                  onTap: onMenuTap,
                ),
                _MobileMenuTile(
                  icon: Icons.local_offer_outlined,
                  label: 'Hot Offers',
                  onTap: onOffersTap,
                ),
                _MobileMenuTile(
                  icon: Icons.my_location,
                  label: 'Delivery Location',
                  onTap: onLocationTap,
                ),
                _MobileMenuTile(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Cart ($cartCount)',
                  onTap: onCartTap,
                ),
                _MobileMenuTile(
                  icon: Icons.location_on_outlined,
                  label: 'Branches',
                  onTap: onBranchesTap,
                ),
                _MobileMenuTile(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'Owner Login',
                  onTap: onOwnerTap,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onMenuTap();
                    },
                    icon: const Icon(Icons.shopping_bag_outlined),
                    label: const Text('Order Now'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader({
    required this.onMenuTap,
    required this.onOffersTap,
    required this.onCartTap,
    required this.onLanguageTap,
    required this.onAccountTap,
    required this.onOwnerTap,
    required this.cartCount,
  });

  final VoidCallback onMenuTap;
  final VoidCallback onOffersTap;
  final VoidCallback onCartTap;
  final VoidCallback onLanguageTap;
  final VoidCallback onAccountTap;
  final VoidCallback onOwnerTap;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const _HeaderLogo(),
          Align(
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _HeaderTextButton(label: 'العربية', onTap: onLanguageTap),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: onOffersTap,
                  icon: const Icon(Icons.sell_rounded, size: 17),
                  label: const Text('My Loyalty Points'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                TextButton.icon(
                  onPressed: onCartTap,
                  icon: const Icon(Icons.shopping_cart, color: Colors.white),
                  label: const Text('CART'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
                _CartCount(count: cartCount),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _HeaderTextButton(
                  label: 'Create an account',
                  onTap: onAccountTap,
                ),
                _HeaderTextButton(label: 'Login', onTap: onOwnerTap),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader({required this.onMenuTap, required this.onCartTap});

  final VoidCallback onMenuTap;
  final VoidCallback onCartTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          IconButton(
            tooltip: 'Open navigation',
            onPressed: onMenuTap,
            color: Colors.white,
            icon: const Icon(Icons.menu_rounded),
          ),
          const Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _HeaderLogo(compact: true),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Cart',
            onPressed: onCartTap,
            color: Colors.white,
            icon: const Icon(Icons.shopping_cart),
          ),
        ],
      ),
    );
  }
}

class _HeaderLogo extends StatelessWidget {
  const _HeaderLogo({this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final fontSize = compact ? 16.0 : 20.0;
    final logoWidth = compact ? 34.0 : 44.0;
    final logoHeight = compact ? 28.0 : 34.0;
    final gap = compact ? 5.0 : 8.0;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'SOPRANO',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: fontSize,
          ),
        ),
        SizedBox(width: gap),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.asset(
            BrandAssets.logo,
            width: logoWidth,
            height: logoHeight,
            fit: BoxFit.cover,
          ),
        ),
        SizedBox(width: gap),
        Text(
          'BURGER',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: fontSize,
          ),
        ),
      ],
    );
  }
}

class _HeaderTextButton extends StatelessWidget {
  const _HeaderTextButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        textStyle: const TextStyle(fontWeight: FontWeight.w900),
      ),
      child: Text(label),
    );
  }
}

class _CartCount extends StatelessWidget {
  const _CartCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
      ),
      child: SizedBox(
        width: 24,
        height: 24,
        child: Center(
          child: Text(
            '$count',
            style: const TextStyle(
              color: AppColors.ink,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _MobileMenuTile extends StatelessWidget {
  const _MobileMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.orange),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
    );
  }
}
