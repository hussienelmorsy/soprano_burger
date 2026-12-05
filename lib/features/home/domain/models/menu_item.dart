enum MenuCategory { beef, chicken, sides, desserts, drinks }

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.badge,
    required this.accentColorValue,
    this.imageUrl = '',
    this.isHotOffer = false,
    this.isTopSelling = false,
    this.isActive = true,
    this.sortOrder = 999,
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final MenuCategory category;
  final String badge;
  final int accentColorValue;
  final String imageUrl;
  final bool isHotOffer;
  final bool isTopSelling;
  final bool isActive;
  final int sortOrder;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: _readInt(json['price']),
      category: MenuCategoryParser.fromWire(json['category'] as String?),
      badge: json['badge'] as String? ?? 'New',
      accentColorValue: _readInt(
        json['accentColorValue'],
        fallback: 0xFFFF7600,
      ),
      imageUrl: json['imageUrl'] as String? ?? '',
      isHotOffer: json['isHotOffer'] as bool? ?? false,
      isTopSelling: json['isTopSelling'] as bool? ?? false,
      isActive: json['isActive'] as bool? ?? true,
      sortOrder: _readInt(json['sortOrder'], fallback: 999),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category.wireName,
      'badge': badge,
      'accentColorValue': accentColorValue,
      'imageUrl': imageUrl,
      'isHotOffer': isHotOffer,
      'isTopSelling': isTopSelling,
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

extension MenuCategoryLabel on MenuCategory {
  String get label {
    switch (this) {
      case MenuCategory.beef:
        return 'Smash';
      case MenuCategory.chicken:
        return 'Chicken';
      case MenuCategory.sides:
        return 'Fries Box';
      case MenuCategory.desserts:
        return 'Desserts';
      case MenuCategory.drinks:
        return 'Drinks';
    }
  }

  String get wireName {
    switch (this) {
      case MenuCategory.beef:
        return 'beef';
      case MenuCategory.chicken:
        return 'chicken';
      case MenuCategory.sides:
        return 'sides';
      case MenuCategory.desserts:
        return 'desserts';
      case MenuCategory.drinks:
        return 'drinks';
    }
  }
}

class MenuCategoryParser {
  const MenuCategoryParser._();

  static MenuCategory fromWire(String? value) {
    for (final category in MenuCategory.values) {
      if (category.wireName == value) {
        return category;
      }
    }

    return MenuCategory.beef;
  }
}
