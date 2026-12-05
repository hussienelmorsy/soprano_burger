import '../../../core/constants/brand_assets.dart';
import '../domain/models/app_feature.dart';
import '../domain/models/branch.dart';
import '../domain/models/home_content.dart';
import '../domain/models/menu_item.dart';
import '../domain/models/offer.dart';
import '../domain/models/social_link.dart';

class SopranoContent {
  const SopranoContent._();

  static const menuItems = <MenuItem>[
    MenuItem(
      id: 'classic-burger',
      name: 'كلاسيك برجر',
      description:
          'سنجل 95 / دبل 135 - عيش راوند - قطعة لحم - كابوتشا - مايونيز - شيدر - خيار مخلل - بطاطس',
      price: 95,
      category: MenuCategory.beef,
      badge: 'Smash',
      accentColorValue: 0xFFFF0000,
      imageUrl: BrandAssets.classicBurger,
      isHotOffer: true,
      isTopSelling: true,
      sortOrder: 1,
    ),
    MenuItem(
      id: 'ranch-burger',
      name: 'رانش برجر',
      description:
          'سنجل 99 / دبل 139 - عيش راوند - قطعة لحم - كابوتشا - رانش - شيدر - خيار مخلل - بطاطس',
      price: 99,
      category: MenuCategory.beef,
      badge: 'Smash',
      accentColorValue: 0xFFFF0000,
      imageUrl: BrandAssets.ranchBurger,
      isTopSelling: true,
      sortOrder: 2,
    ),
    MenuItem(
      id: 'cheddar-burger',
      name: 'شيدر برجر',
      description:
          'سنجل 99 / دبل 139 - عيش راوند - قطعة لحم - كابوتشا - شيدر موزريلا - خيار مخلل - بطاطس',
      price: 99,
      category: MenuCategory.beef,
      badge: 'Cheddar',
      accentColorValue: 0xFFFFA500,
      imageUrl: BrandAssets.cheddarBurger,
      isTopSelling: true,
      sortOrder: 3,
    ),
    MenuItem(
      id: 'mushroom-burger',
      name: 'مشروم برجر',
      description:
          'سنجل 120 / دبل 155 - عيش راوند - قطعة لحم - كابوتشا - شيدر مشروم - خيار مخلل - بطاطس - رانش',
      price: 120,
      category: MenuCategory.beef,
      badge: 'Mushroom',
      accentColorValue: 0xFF7B3F2A,
      imageUrl: BrandAssets.mushroomBurger,
      isHotOffer: true,
      sortOrder: 4,
    ),
    MenuItem(
      id: 'chicken-jalapeno',
      name: 'تشيكن هالبينو',
      description:
          'سنجل 135 / دبل 180 - عيش راوند - قطعة تشيكن - كابوتشا - هالبينو شيدر - تركي مدخن - خيار مخلل - بطاطس - مايونيز',
      price: 135,
      category: MenuCategory.chicken,
      badge: 'Chicken',
      accentColorValue: 0xFFFF0000,
      imageUrl: BrandAssets.chickenJalapeno,
      isHotOffer: true,
      isTopSelling: true,
      sortOrder: 5,
    ),
    MenuItem(
      id: 'chicken-ranch',
      name: 'تشيكن رانش',
      description:
          'سنجل 135 / دبل 180 - عيش راوند - قطعة تشيكن - كابوتشا رانش - تركي مدخن - خيار مخلل - بطاطس',
      price: 135,
      category: MenuCategory.chicken,
      badge: 'Chicken',
      accentColorValue: 0xFFFF0000,
      imageUrl: BrandAssets.chickenRanch,
      isTopSelling: true,
      sortOrder: 6,
    ),
    MenuItem(
      id: 'chicken-bbq',
      name: 'تشيكن باربيكيو',
      description:
          'سنجل 135 / دبل 180 - عيش راوند - قطعة تشيكن - كابوتشا باربيكيو - تركي مدخن - خيار مخلل - بطاطس',
      price: 135,
      category: MenuCategory.chicken,
      badge: 'BBQ',
      accentColorValue: 0xFF7B3F2A,
      imageUrl: BrandAssets.chickenBbq,
      sortOrder: 7,
    ),
    MenuItem(
      id: 'french-chicken',
      name: 'تشيكن فرنساوي',
      description:
          'عيش فرنساوي - قطعة تشيكن - كابوتشا - شيدر - تركي مدخن - خيار مخلل - بطاطس - مايونيز',
      price: 150,
      category: MenuCategory.chicken,
      badge: 'French',
      accentColorValue: 0xFFFFA500,
      imageUrl: BrandAssets.frenchChicken,
      isHotOffer: true,
      sortOrder: 8,
    ),
    MenuItem(
      id: 'smash-fries',
      name: 'بطاطس سماش',
      description: 'بطاطس - قطعة لحم - شيدر - هالبينو',
      price: 85,
      category: MenuCategory.sides,
      badge: 'Fries Box',
      accentColorValue: 0xFFFFA500,
      imageUrl: BrandAssets.smashFries,
      isHotOffer: true,
      isTopSelling: true,
      sortOrder: 9,
    ),
    MenuItem(
      id: 'chicken-fries',
      name: 'بطاطس تشيكن',
      description: 'بطاطس - قطعة ستربس - شيدر - تركي مدخن - هالبينو',
      price: 95,
      category: MenuCategory.sides,
      badge: 'Fries Box',
      accentColorValue: 0xFFFF0000,
      imageUrl: BrandAssets.chickenFries,
      isHotOffer: true,
      isTopSelling: true,
      sortOrder: 10,
    ),
    MenuItem(
      id: 'cheddar-fries',
      name: 'بطاطس شيدر',
      description: 'بطاطس - شيدر - هالبينو',
      price: 40,
      category: MenuCategory.sides,
      badge: 'Fries Box',
      accentColorValue: 0xFFFFA500,
      imageUrl: BrandAssets.cheddarFries,
      sortOrder: 11,
    ),
    MenuItem(
      id: 'extra-fries',
      name: 'اضافة بطاطس',
      description: 'بطاطس بهارات',
      price: 25,
      category: MenuCategory.sides,
      badge: 'Extra',
      accentColorValue: 0xFFFFA500,
      imageUrl: BrandAssets.extraFries,
      sortOrder: 12,
    ),
  ];

  static final offers = <Offer>[
    Offer(
      id: 'smash-burger-menu',
      title: 'Smash Burger',
      headline: 'SMASH BURGER',
      productId: menuItems[0].id,
      price: 95,
      product: menuItems[0],
      sortOrder: 1,
    ),
    Offer(
      id: 'chicken-burger-menu',
      title: 'Chicken Burger',
      headline: 'CHICKEN BURGER',
      productId: menuItems[4].id,
      price: 135,
      product: menuItems[4],
      sortOrder: 2,
    ),
    Offer(
      id: 'fries-box-menu',
      title: 'Fries Box',
      headline: 'FRIES BOX',
      productId: menuItems[9].id,
      price: 95,
      product: menuItems[9],
      sortOrder: 3,
    ),
    Offer(
      id: 'mushroom-double',
      title: 'Mushroom Double',
      headline: 'DOUBLE SMASH',
      productId: menuItems[3].id,
      price: 155,
      product: menuItems[3],
      sortOrder: 4,
    ),
  ];

  static const socialLinks = <SocialLink>[
    SocialLink(
      platform: 'Facebook',
      url: 'https://www.facebook.com/profile.php?id=61579857233538',
    ),
    SocialLink(
      platform: 'Instagram',
      url: 'https://www.instagram.com/sopranoburger/',
    ),
    SocialLink(platform: 'WhatsApp', url: 'https://wa.me/201030742192'),
  ];

  static final fallbackContent = HomeContent(
    products: menuItems,
    offers: offers,
    socialLinks: socialLinks,
  );

  static const branches = <Branch>[
    Branch(
      name: 'Soprano Burger',
      address: 'Order by WhatsApp',
      hours: 'Daily',
    ),
  ];

  static const appFeatures = <AppFeature>[
    AppFeature(
      title: 'WhatsApp ordering',
      description: 'Order directly through 01030742192.',
    ),
    AppFeature(
      title: 'Fresh menu updates',
      description: 'Owner panel keeps products, prices, and offers current.',
    ),
    AppFeature(
      title: 'Mobile-ready code',
      description: 'The same Flutter structure can grow into a mobile app.',
    ),
  ];
}
