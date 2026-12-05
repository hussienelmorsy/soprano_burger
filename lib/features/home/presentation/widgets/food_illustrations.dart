import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/models/menu_item.dart';

class BurgerHeroIllustration extends StatelessWidget {
  const BurgerHeroIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _BurgerHeroPainter());
  }
}

class MenuItemIllustration extends StatelessWidget {
  const MenuItemIllustration({required this.item, super.key});

  final MenuItem item;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _MenuItemPainter(
        category: item.category,
        accent: Color(item.accentColorValue),
      ),
    );
  }
}

class _BurgerHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bun = Paint()..color = const Color(0xFFFFD184);
    final bunDark = Paint()..color = const Color(0xFFF59B24);
    final cheese = Paint()..color = AppColors.golden;
    final patty = Paint()..color = AppColors.cocoa;
    final lettuce = Paint()..color = AppColors.leafy;
    final tomato = Paint()..color = AppColors.tomato;
    final plate = Paint()..color = Colors.white;
    final shadow = Paint()..color = AppColors.ink.withValues(alpha: 0.18);

    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final burgerWidth = w * 0.78;
    final left = centerX - burgerWidth / 2;
    final right = centerX + burgerWidth / 2;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, h * 0.83),
        width: burgerWidth * 1.05,
        height: h * 0.12,
      ),
      shadow,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left - 18, h * 0.75, burgerWidth + 36, h * 0.09),
        const Radius.circular(40),
      ),
      plate,
    );

    final topBunPath = Path()
      ..moveTo(left, h * 0.43)
      ..quadraticBezierTo(centerX, h * 0.08, right, h * 0.43)
      ..quadraticBezierTo(right + 10, h * 0.53, right - 32, h * 0.54)
      ..lineTo(left + 32, h * 0.54)
      ..quadraticBezierTo(left - 10, h * 0.53, left, h * 0.43)
      ..close();
    canvas.drawPath(topBunPath, bun);

    final seedPaint = Paint()..color = Colors.white;
    for (final seed in <Offset>[
      Offset(w * 0.38, h * 0.33),
      Offset(w * 0.48, h * 0.27),
      Offset(w * 0.58, h * 0.33),
      Offset(w * 0.66, h * 0.39),
    ]) {
      canvas.save();
      canvas.translate(seed.dx, seed.dy);
      canvas.rotate(-0.45);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset.zero,
            width: w * 0.065,
            height: h * 0.024,
          ),
          const Radius.circular(12),
        ),
        seedPaint,
      );
      canvas.restore();
    }

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 14, h * 0.55, burgerWidth - 28, h * 0.08),
        const Radius.circular(18),
      ),
      tomato,
    );

    final lettucePath = Path()..moveTo(left + 16, h * 0.64);
    for (var i = 0; i <= 8; i++) {
      final x = left + 16 + (burgerWidth - 32) * (i / 8);
      final y = h * (i.isEven ? 0.62 : 0.68);
      lettucePath.quadraticBezierTo(x, y, x + burgerWidth / 16, h * 0.64);
    }
    lettucePath
      ..lineTo(right - 10, h * 0.69)
      ..lineTo(left + 10, h * 0.69)
      ..close();
    canvas.drawPath(lettucePath, lettuce);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 2, h * 0.66, burgerWidth - 4, h * 0.09),
        const Radius.circular(18),
      ),
      patty,
    );

    final cheesePath = Path()
      ..moveTo(left + 34, h * 0.74)
      ..lineTo(right - 36, h * 0.74)
      ..lineTo(right - 70, h * 0.81)
      ..lineTo(centerX + 22, h * 0.76)
      ..lineTo(centerX - 6, h * 0.83)
      ..lineTo(left + 72, h * 0.75)
      ..lineTo(left + 44, h * 0.81)
      ..close();
    canvas.drawPath(cheesePath, cheese);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 38, h * 0.78, burgerWidth - 76, h * 0.08),
        const Radius.circular(18),
      ),
      bunDark,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _MenuItemPainter extends CustomPainter {
  _MenuItemPainter({required this.category, required this.accent});

  final MenuCategory category;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    switch (category) {
      case MenuCategory.beef:
      case MenuCategory.chicken:
        _paintBurger(canvas, size);
      case MenuCategory.sides:
        _paintFries(canvas, size);
      case MenuCategory.desserts:
        _paintDessert(canvas, size);
      case MenuCategory.drinks:
        _paintDrink(canvas, size);
    }
  }

  void _paintBurger(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerX = w / 2;
    final width = w * 0.72;
    final left = centerX - width / 2;
    final top = h * 0.24;

    final shadow = Paint()..color = AppColors.ink.withValues(alpha: 0.12);
    final bun = Paint()..color = const Color(0xFFFFCF7B);
    final accentPaint = Paint()..color = accent;
    final patty = Paint()
      ..color = category == MenuCategory.chicken
          ? const Color(0xFFC87922)
          : AppColors.cocoa;
    final lettuce = Paint()..color = AppColors.leafy;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(centerX, h * 0.82),
        width: width * 0.95,
        height: h * 0.16,
      ),
      shadow,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, width, h * 0.23),
        const Radius.circular(48),
      ),
      bun,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 10, h * 0.51, width - 20, h * 0.08),
        const Radius.circular(18),
      ),
      accentPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 4, h * 0.60, width - 8, h * 0.10),
        const Radius.circular(18),
      ),
      lettuce,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 6, h * 0.67, width - 12, h * 0.13),
        const Radius.circular(18),
      ),
      patty,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + 24, h * 0.78, width - 48, h * 0.10),
        const Radius.circular(18),
      ),
      bun,
    );
  }

  void _paintFries(Canvas canvas, Size size) {
    final cup = Paint()..color = accent;
    final fry = Paint()..color = AppColors.golden;
    final shadow = Paint()..color = AppColors.ink.withValues(alpha: 0.12);
    final w = size.width;
    final h = size.height;
    final center = w / 2;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center, h * 0.84),
        width: w * 0.55,
        height: h * 0.13,
      ),
      shadow,
    );

    for (var i = 0; i < 5; i++) {
      final x = center - w * 0.22 + i * w * 0.11;
      canvas.save();
      canvas.translate(x, h * 0.26);
      canvas.rotate((i - 2) * 0.08);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, w * 0.075, h * 0.48),
          const Radius.circular(9),
        ),
        fry,
      );
      canvas.restore();
    }

    final cupPath = Path()
      ..moveTo(center - w * 0.26, h * 0.48)
      ..lineTo(center + w * 0.26, h * 0.48)
      ..lineTo(center + w * 0.18, h * 0.86)
      ..lineTo(center - w * 0.18, h * 0.86)
      ..close();
    canvas.drawPath(cupPath, cup);
  }

  void _paintDessert(Canvas canvas, Size size) {
    final plate = Paint()..color = Colors.white;
    final crust = Paint()..color = const Color(0xFFB66535);
    final chocolate = Paint()..color = accent;
    final shadow = Paint()..color = AppColors.ink.withValues(alpha: 0.12);
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h * 0.62);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.82),
        width: w * 0.62,
        height: h * 0.12,
      ),
      shadow,
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: w * 0.62, height: h * 0.20),
      plate,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: w * 0.46, height: h * 0.28),
        const Radius.circular(14),
      ),
      crust,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, h * 0.56),
          width: w * 0.38,
          height: h * 0.18,
        ),
        const Radius.circular(12),
      ),
      chocolate,
    );
  }

  void _paintDrink(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final glass = Paint()..color = Colors.white;
    final drink = Paint()..color = accent;
    final straw = Paint()..color = AppColors.tomato;
    final shadow = Paint()..color = AppColors.ink.withValues(alpha: 0.12);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w / 2, h * 0.86),
        width: w * 0.38,
        height: h * 0.10,
      ),
      shadow,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, h * 0.58),
          width: w * 0.34,
          height: h * 0.55,
        ),
        const Radius.circular(18),
      ),
      glass,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(w / 2, h * 0.64),
          width: w * 0.28,
          height: h * 0.33,
        ),
        const Radius.circular(14),
      ),
      drink,
    );
    canvas.save();
    canvas.translate(w * 0.56, h * 0.18);
    canvas.rotate(-0.24);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w * 0.045, h * 0.42),
        const Radius.circular(8),
      ),
      straw,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MenuItemPainter oldDelegate) {
    return oldDelegate.category != category || oldDelegate.accent != accent;
  }
}
