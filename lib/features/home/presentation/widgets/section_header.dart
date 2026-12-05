import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.kicker,
    required this.title,
    required this.description,
    super.key,
    this.centered = false,
    this.kickerColor,
    this.titleColor,
    this.descriptionColor,
  });

  final String kicker;
  final String title;
  final String description;
  final bool centered;
  final Color? kickerColor;
  final Color? titleColor;
  final Color? descriptionColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          kicker.toUpperCase(),
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: textTheme.labelLarge?.copyWith(
            color: kickerColor ?? AppColors.orange,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: textTheme.displayMedium?.copyWith(color: titleColor),
        ),
        const SizedBox(height: 14),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            description,
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: textTheme.bodyLarge?.copyWith(color: descriptionColor),
          ),
        ),
      ],
    );
  }
}
