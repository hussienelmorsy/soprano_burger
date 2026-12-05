import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/localization/app_language.dart';
import '../../../core/theme/app_colors.dart';
import '../data/delivery_location_service.dart';
import '../data/menu_repository.dart';
import '../data/soprano_content.dart';
import '../domain/models/cart_line.dart';
import '../domain/models/delivery_location.dart';
import '../domain/models/home_content.dart';
import '../domain/models/menu_item.dart';
import '../domain/models/order_draft.dart';
import 'widgets/brand_nav_bar.dart';
import 'widgets/cart_order_sheet.dart';
import 'widgets/footer_section.dart';
import 'widgets/hero_section.dart';
import 'widgets/menu_section.dart';
import 'widgets/side_actions.dart';

class HomePage extends StatefulWidget {
  const HomePage({required this.repository, super.key});

  final MenuRepository repository;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _menuKey = GlobalKey();
  final _offersKey = GlobalKey();
  final _branchesKey = GlobalKey();
  late final MenuRepository _repository;
  late final DeliveryLocationService _locationService;
  HomeContent _content = SopranoContent.fallbackContent;
  HomeContentSource? _contentSource;
  Object? _contentError;
  DeliveryLocation? _deliveryLocation;
  final Map<String, CartLine> _cart = {};

  static const _whatsAppNumber = '201030742192';
  static const _phoneNumber = '01030742192';

  List<CartLine> get _cartLines {
    return _cart.values.toList()..sort(
      (left, right) => left.item.sortOrder.compareTo(right.item.sortOrder),
    );
  }

  int get _cartCount {
    return _cart.values.fold(0, (sum, line) => sum + line.quantity);
  }

  Map<String, int> get _cartQuantities {
    return {
      for (final entry in _cart.entries) entry.key: entry.value.quantity,
    };
  }

  @override
  void initState() {
    super.initState();
    _repository = widget.repository;
    _locationService = createDeliveryLocationService();
    _loadContent();
  }

  Future<void> _loadContent() async {
    final HomeContentLoadResult result;

    try {
      result = await _repository.loadHomeContentWithStatus();
    } catch (error) {
      result = HomeContentLoadResult(
        content: SopranoContent.fallbackContent,
        source: HomeContentSource.fallback,
        error: error,
      );
    }

    if (!mounted) {
      return;
    }

    setState(() {
      _content = result.content;
      _contentSource = result.source;
      _contentError = result.error;
    });
  }

  void _scrollTo(GlobalKey key) {
    final context = key.currentContext;

    if (context == null) {
      return;
    }

    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
    );
  }

  void _addToCart(MenuItem item) {
    late final int quantity;

    setState(() {
      final current = _cart[item.id];
      final updated = current == null
          ? CartLine(item: item, quantity: 1)
          : current.copyWith(quantity: current.quantity + 1);
      _cart[item.id] = updated;
      quantity = updated.quantity;
    });

    final strings = context.strings;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(strings.addedToCart(item.name, quantity)),
        action: SnackBarAction(label: strings.cart, onPressed: _openCartSheet),
      ),
    );
  }

  void _syncCartLines(List<CartLine> lines) {
    setState(() {
      _cart
        ..clear()
        ..addEntries(lines.map((line) => MapEntry(line.item.id, line)));
    });
  }

  Future<DeliveryLocation?> _detectLocation() async {
    try {
      final location = await _locationService.detect();

      if (!mounted) {
        return location;
      }

      setState(() {
        _deliveryLocation = location;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${context.strings.locationDetected}: ${location.shortLabel}'),
        ),
      );
      return location;
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.strings.locationFailed)));
      }
      return null;
    }
  }

  void _openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return CartOrderSheet(
          initialLines: _cartLines,
          initialLocation: _deliveryLocation,
          onDetectLocation: _detectLocation,
          onCartChanged: _syncCartLines,
          onSubmitOrder: _submitOrder,
          onBrowseMenu: () {
            Navigator.of(context).pop();
            _scrollTo(_menuKey);
          },
        );
      },
    );
  }

  Future<void> _submitOrder(OrderDraft draft) async {
    final message = _buildWhatsAppInvoice(draft);
    final opened = await _openWhatsAppMessage(message);

    if (!opened || !mounted) {
      return;
    }

    setState(_cart.clear);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.strings.orderSent)),
    );
  }

  String _buildWhatsAppInvoice(OrderDraft draft) {
    final buffer = StringBuffer()
      ..writeln('طلب جديد من موقع Soprano Burger')
      ..writeln('------------------------------')
      ..writeln('اسم العميل: ${draft.customerName}')
      ..writeln('موبايل العميل: ${draft.customerPhone}')
      ..writeln('العنوان: ${draft.address}');

    final location = draft.location;
    if (location != null) {
      buffer
        ..writeln('اللوكيشن: ${location.mapUrl}')
        ..writeln('تفاصيل اللوكيشن: ${location.shortLabel}')
        ..writeln(
          'دقة GPS تقريبًا: ${location.accuracy.toStringAsFixed(0)} متر',
        );
    }

    buffer
      ..writeln('------------------------------')
      ..writeln('الفاتورة:');

    for (final line in draft.lines) {
      buffer.writeln(
        '${line.quantity} x ${line.item.name} - EGP ${line.item.price} = EGP ${line.total}',
      );
    }

    buffer
      ..writeln('------------------------------')
      ..writeln('الإجمالي: EGP ${draft.total}');

    if (draft.notes.trim().isNotEmpty) {
      buffer.writeln('ملاحظات: ${draft.notes.trim()}');
    }

    return buffer.toString();
  }

  Future<bool> _openWhatsAppMessage(String text) async {
    final uri = Uri.parse(
      'https://wa.me/$_whatsAppNumber?text=${Uri.encodeComponent(text)}',
    );

    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.strings.whatsAppFailed)));
    }
    return opened;
  }

  Future<void> _callStore() async {
    final uri = Uri(scheme: 'tel', path: _phoneNumber);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.strings.callFailed)),
      );
    }
  }

  Future<void> _sendFeedback() async {
    await _openWhatsAppMessage('Feedback for Soprano Burger website:\n');
  }

  void _showSoon(String feature) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.strings.featureSoon(feature))));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final locationLabel =
        _deliveryLocation?.shortLabel ?? strings.exactAddressFallback;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          SafeArea(
            child: SelectionArea(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BrandNavBar(
                      onMenuTap: () => _scrollTo(_menuKey),
                      onOffersTap: () => _scrollTo(_offersKey),
                      onBranchesTap: () => _scrollTo(_branchesKey),
                      onCartTap: _openCartSheet,
                      onLocationTap: _detectLocation,
                      onLanguageTap: () =>
                          context.setLanguage(context.language.toggled),
                      onAccountTap: () => _showSoon(strings.customerAccounts),
                      onOwnerTap: () =>
                          Navigator.of(context).pushNamed('/admin'),
                      cartCount: _cartCount,
                      locationLabel: locationLabel,
                    ),
                    _ConnectionNotice(
                      source: _contentSource,
                      error: _contentError,
                      onRetry: _loadContent,
                    ),
                    HeroSection(onViewMenu: () => _scrollTo(_menuKey)),
                    MenuSection(
                      key: _menuKey,
                      offersKey: _offersKey,
                      products: _content.products,
                      offers: _content.offers,
                      cartQuantities: _cartQuantities,
                      onAddToCart: _addToCart,
                      onViewFullMenu: () => _scrollTo(_menuKey),
                    ),
                    FooterSection(
                      key: _branchesKey,
                      socialLinks: _content.socialLinks,
                      onMenuTap: () => _scrollTo(_menuKey),
                      onCartTap: _openCartSheet,
                      onOwnerTap: () =>
                          Navigator.of(context).pushNamed('/admin'),
                      onCallTap: _callStore,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SideActions(
            onCartTap: _openCartSheet,
            onCallTap: _callStore,
            onFeedbackTap: _sendFeedback,
            cartCount: _cartCount,
          ),
        ],
      ),
    );
  }
}

class _ConnectionNotice extends StatelessWidget {
  const _ConnectionNotice({
    required this.source,
    required this.error,
    required this.onRetry,
  });

  final HomeContentSource? source;
  final Object? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (source == null || source == HomeContentSource.local) {
      return const SizedBox.shrink();
    }

    final strings = context.strings;
    final offline = source == HomeContentSource.fallback;

    return Material(
      color: offline ? const Color(0xFFFFF3E8) : const Color(0xFFEAF8EE),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          children: [
            Icon(
              offline ? Icons.wifi_off_rounded : Icons.wifi_rounded,
              color: offline ? AppColors.orange : AppColors.leafy,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                offline ? strings.offlineMessage : strings.connectedMessage,
                style: TextStyle(
                  color: offline ? AppColors.ink : AppColors.leafy,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (offline)
              TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded),
                label: Text(strings.isArabic ? 'إعادة المحاولة' : 'Retry'),
              ),
          ],
        ),
      ),
    );
  }
}
