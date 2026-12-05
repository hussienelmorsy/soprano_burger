import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';

class SideActions extends StatelessWidget {
  const SideActions({
    required this.onCartTap,
    required this.onCallTap,
    required this.onFeedbackTap,
    required this.cartCount,
    super.key,
  });

  final VoidCallback onCartTap;
  final VoidCallback onCallTap;
  final VoidCallback onFeedbackTap;
  final int cartCount;

  @override
  Widget build(BuildContext context) {
    final compact = AppBreakpoints.isCompact(context);

    return IgnorePointer(
      ignoring: false,
      child: SizedBox.expand(
        child: Stack(
          children: [
            if (!compact) ...[
              Positioned(
                left: 14,
                top: 260,
                child: _RoundAction(
                  tooltip: 'Call us 01030742192',
                  icon: Icons.phone_in_talk_rounded,
                  onPressed: onCallTap,
                ),
              ),
              Positioned(
                right: 14,
                top: 260,
                child: _RoundAction(
                  tooltip: 'Submit feedback',
                  icon: Icons.feedback_outlined,
                  onPressed: onFeedbackTap,
                ),
              ),
            ],
            Positioned(
              right: 24,
              bottom: 24,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  FloatingActionButton(
                    tooltip: 'Cart',
                    onPressed: onCartTap,
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    child: const Icon(Icons.shopping_basket_rounded),
                  ),
                  if (cartCount > 0)
                    Positioned(
                      right: -2,
                      top: -4,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: AppColors.ink,
                          shape: BoxShape.circle,
                        ),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: Center(
                            child: Text(
                              '$cartCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoundAction extends StatelessWidget {
  const _RoundAction({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton.filled(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.orange,
        foregroundColor: AppColors.ink,
      ),
      icon: Icon(icon),
    );
  }
}
