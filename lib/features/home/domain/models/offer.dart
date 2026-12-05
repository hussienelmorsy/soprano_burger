import 'menu_item.dart';

class Offer {
  const Offer({
    required this.id,
    required this.title,
    required this.headline,
    required this.productId,
    required this.price,
    required this.product,
    this.isActive = true,
    this.sortOrder = 999,
  });

  final String id;
  final String title;
  final String headline;
  final String productId;
  final int price;
  final MenuItem product;
  final bool isActive;
  final int sortOrder;

  factory Offer.fromJson(Map<String, dynamic> json) {
    final productJson = json['product'];
    final product = productJson is Map<String, dynamic>
        ? MenuItem.fromJson(productJson)
        : const MenuItem(
            id: '',
            name: 'Offer item',
            description: '',
            price: 0,
            category: MenuCategory.beef,
            badge: 'Offer',
            accentColorValue: 0xFFFF7600,
          );

    return Offer(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      headline: json['headline'] as String? ?? '',
      productId: json['productId'] as String? ?? product.id,
      price: _readInt(json['price'], fallback: product.price),
      product: product,
      isActive: json['isActive'] as bool? ?? true,
      sortOrder: _readInt(json['sortOrder'], fallback: 999),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'headline': headline,
      'productId': productId,
      'price': price,
      'isActive': isActive,
      'sortOrder': sortOrder,
    };
  }

  static int _readInt(Object? value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.round();
    }

    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}
