import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soprano_burger/app/soprano_burger_app.dart';
import 'package:soprano_burger/features/home/data/menu_repository.dart';

void main() {
  testWidgets('renders Soprano Burger landing experience', (tester) async {
    await tester.pumpWidget(
      const SopranoBurgerApp(menuRepository: LocalMenuRepository()),
    );

    expect(find.text('WE GRILL FUN'), findsOneWidget);
    expect(find.text('HOT OFFERS'), findsOneWidget);
    expect(find.text('كلاسيك برجر'), findsWidgets);
  });

  testWidgets('menu category chips are interactive', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const SopranoBurgerApp(menuRepository: LocalMenuRepository()),
    );
    await tester.scrollUntilVisible(
      find.text('CHICKEN'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('CHICKEN'));
    await tester.pumpAndSettle();

    expect(find.text('تشيكن هالبينو'), findsWidgets);
  });

  testWidgets('cart opens with added products', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1280, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      const SopranoBurgerApp(menuRepository: LocalMenuRepository()),
    );
    await tester.scrollUntilVisible(
      find.byTooltip('Add كلاسيك برجر').first,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byTooltip('Add كلاسيك برجر').first);
    await tester.pump();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Cart Details'), findsOneWidget);
    expect(find.text('كلاسيك برجر'), findsWidgets);
    expect(find.text('EGP 95'), findsWidgets);
  });

  testWidgets('home page renders on mobile and desktop widths', (tester) async {
    for (final size in [const Size(390, 844), const Size(1366, 900)]) {
      await tester.binding.setSurfaceSize(size);
      await tester.pumpWidget(
        const SopranoBurgerApp(menuRepository: LocalMenuRepository()),
      );
      await tester.pumpAndSettle();

      expect(find.text('WE GRILL FUN'), findsOneWidget);
      expect(find.text('HOT OFFERS'), findsOneWidget);
    }

    await tester.binding.setSurfaceSize(null);
  });
}
