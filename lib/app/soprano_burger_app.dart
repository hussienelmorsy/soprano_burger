import 'package:flutter/material.dart';

import '../core/localization/app_language.dart';
import '../core/theme/app_theme.dart';
import '../features/admin/presentation/admin_page.dart';
import '../features/home/data/menu_repository.dart';
import '../features/home/presentation/home_page.dart';

class SopranoBurgerApp extends StatefulWidget {
  const SopranoBurgerApp({
    super.key,
    this.menuRepository = const ResilientMenuRepository(),
  });

  final MenuRepository menuRepository;

  @override
  State<SopranoBurgerApp> createState() => _SopranoBurgerAppState();
}

class _SopranoBurgerAppState extends State<SopranoBurgerApp> {
  AppLanguage _language = AppLanguage.en;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Soprano Burger',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routes: {
        '/': (_) => HomePage(repository: widget.menuRepository),
        AdminPage.routeName: (_) => const AdminPage(),
      },
      builder: (context, child) {
        return AppLanguageScope(
          language: _language,
          onLanguageChanged: (language) {
            setState(() {
              _language = language;
            });
          },
          child: Directionality(
            textDirection: _language.textDirection,
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
    );
  }
}
