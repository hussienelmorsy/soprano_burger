import 'menu_item.dart';
import 'offer.dart';
import 'social_link.dart';

class HomeContent {
  const HomeContent({
    required this.products,
    required this.offers,
    required this.socialLinks,
    this.isFromBackend = false,
  });

  final List<MenuItem> products;
  final List<Offer> offers;
  final List<SocialLink> socialLinks;
  final bool isFromBackend;

  factory HomeContent.fromJson(Map<String, dynamic> json) {
    final products =
        (json['products'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(MenuItem.fromJson)
            .toList()
          ..sort((left, right) => left.sortOrder.compareTo(right.sortOrder));

    final offers =
        (json['offers'] as List<dynamic>? ?? [])
            .whereType<Map<String, dynamic>>()
            .map(Offer.fromJson)
            .where((offer) => offer.product.id.isNotEmpty)
            .toList()
          ..sort((left, right) => left.sortOrder.compareTo(right.sortOrder));

    final socialLinks = (json['socialLinks'] as List<dynamic>? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(SocialLink.fromJson)
        .toList();

    return HomeContent(
      products: products,
      offers: offers,
      socialLinks: socialLinks,
      isFromBackend: true,
    );
  }
}
