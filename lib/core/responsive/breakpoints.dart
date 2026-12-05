import 'package:flutter/material.dart';

enum ScreenClass { compact, medium, expanded }

class AppBreakpoints {
  const AppBreakpoints._();

  static const compact = 640.0;
  static const expanded = 1024.0;
  static const maxContentWidth = 1180.0;

  static ScreenClass of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < compact) {
      return ScreenClass.compact;
    }

    if (width < expanded) {
      return ScreenClass.medium;
    }

    return ScreenClass.expanded;
  }

  static bool isCompact(BuildContext context) {
    return of(context) == ScreenClass.compact;
  }

  static bool isExpanded(BuildContext context) {
    return of(context) == ScreenClass.expanded;
  }

  static double pagePadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < compact) {
      return 20;
    }

    if (width < expanded) {
      return 32;
    }

    return 48;
  }
}

class MaxWidth extends StatelessWidget {
  const MaxWidth({
    required this.child,
    super.key,
    this.maxWidth = AppBreakpoints.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
