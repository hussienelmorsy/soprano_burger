import 'package:flutter/material.dart';

import '../../../../core/constants/brand_assets.dart';
import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({required this.onViewMenu, super.key});

  final VoidCallback onViewMenu;

  @override
  Widget build(BuildContext context) {
    final compact = AppBreakpoints.isCompact(context);
    final padding = AppBreakpoints.pagePadding(context);

    return ColoredBox(
      color: Colors.black,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          padding,
          compact ? 34 : 70,
          padding,
          compact ? 34 : 72,
        ),
        child: MaxWidth(
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (!compact)
                Positioned.fill(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      _SliderArrow(icon: Icons.chevron_left_rounded),
                      _SliderArrow(icon: Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              compact
                  ? Column(
                      children: [
                        _HeroMessage(onViewMenu: onViewMenu, compact: true),
                        const SizedBox(height: 22),
                        const SizedBox(height: 220, child: _HeroPhoto()),
                      ],
                    )
                  : Row(
                      children: [
                        const Expanded(
                          flex: 4,
                          child: SizedBox(height: 320, child: _HeroPhoto()),
                        ),
                        const SizedBox(width: 36),
                        Expanded(
                          flex: 6,
                          child: _HeroMessage(
                            onViewMenu: onViewMenu,
                            compact: false,
                          ),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroMessage extends StatelessWidget {
  const _HeroMessage({required this.onViewMenu, required this.compact});

  final VoidCallback onViewMenu;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: compact
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          'WE GRILL FUN',
          textAlign: compact ? TextAlign.center : TextAlign.start,
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            color: Colors.white,
            fontSize: compact ? 46 : 86,
            fontWeight: FontWeight.w900,
            height: 0.9,
          ),
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: onViewMenu,
          child: Text(
            'click here to view soprano boxes',
            textAlign: compact ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              decoration: TextDecoration.underline,
              decorationColor: Colors.white,
              fontSize: compact ? 17 : 23,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroPhoto extends StatelessWidget {
  const _HeroPhoto();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(BrandAssets.heroFoodSpread, fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.08),
                  Colors.black.withValues(alpha: 0.38),
                ],
              ),
            ),
          ),
          const Positioned(left: 14, top: 14, child: _YardBadge(size: 126)),
        ],
      ),
    );
  }
}

class _YardBadge extends StatelessWidget {
  const _YardBadge({this.size = 170});

  final double size;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.orange,
        borderRadius: BorderRadius.circular(8),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: Padding(
          padding: EdgeInsets.all(size * 0.08),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.cream,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.ink, width: 3),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    BrandAssets.logo,
                    width: size * 0.48,
                    height: size * 0.32,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: size * 0.05),
                Text(
                  'SOPRANO',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: size * 0.12,
                    fontWeight: FontWeight.w900,
                    height: 0.9,
                  ),
                ),
                Text(
                  'YARD',
                  style: TextStyle(
                    color: AppColors.ink,
                    fontSize: size * 0.2,
                    fontWeight: FontWeight.w900,
                    height: 0.9,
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

class _SliderArrow extends StatelessWidget {
  const _SliderArrow({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.orange.withValues(alpha: 0.85),
        shape: BoxShape.circle,
      ),
      child: SizedBox(
        width: 34,
        height: 34,
        child: Icon(icon, color: AppColors.ink),
      ),
    );
  }
}
