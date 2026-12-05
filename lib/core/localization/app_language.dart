import 'package:flutter/material.dart';

enum AppLanguage { en, ar }

extension AppLanguageDetails on AppLanguage {
  TextDirection get textDirection {
    return this == AppLanguage.ar ? TextDirection.rtl : TextDirection.ltr;
  }

  String get code {
    return this == AppLanguage.ar ? 'ar' : 'en';
  }

  AppLanguage get toggled {
    return this == AppLanguage.ar ? AppLanguage.en : AppLanguage.ar;
  }
}

class AppLanguageScope extends InheritedWidget {
  const AppLanguageScope({
    required this.language,
    required this.onLanguageChanged,
    required super.child,
    super.key,
  });

  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;

  static AppLanguageScope of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<AppLanguageScope>();
    assert(scope != null, 'AppLanguageScope was not found in the widget tree.');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppLanguageScope oldWidget) {
    return language != oldWidget.language;
  }
}

extension AppLanguageContext on BuildContext {
  AppLanguage get language {
    return AppLanguageScope.of(this).language;
  }

  AppStrings get strings {
    return AppStrings(AppLanguageScope.of(this).language);
  }

  void setLanguage(AppLanguage language) {
    AppLanguageScope.of(this).onLanguageChanged(language);
  }
}

class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isArabic => language == AppLanguage.ar;

  String get languageButton => isArabic ? 'English' : 'العربية';
  String get menu => isArabic ? 'المنيو' : 'Menu';
  String get hotOffers => isArabic ? 'العروض' : 'Hot Offers';
  String get branches => isArabic ? 'الفروع' : 'Branches';
  String get deliveryLocation => isArabic ? 'عنوان التوصيل' : 'Delivery Location';
  String get cart => isArabic ? 'السلة' : 'Cart';
  String cartWithCount(int count) => isArabic ? 'السلة ($count)' : 'Cart ($count)';
  String get ownerLogin => isArabic ? 'دخول المدير' : 'Owner Login';
  String get createAccount => isArabic ? 'إنشاء حساب' : 'Create an account';
  String get login => isArabic ? 'دخول' : 'Login';
  String get loyalty => isArabic ? 'نقاط الولاء' : 'My Loyalty Points';
  String deliveryTo(String location) {
    return isArabic ? 'التوصيل إلى $location' : 'Delivery to $location';
  }

  String get exactAddressFallback {
    return isArabic ? 'عنوانك بالتفصيل' : 'your exact address';
  }

  String get orderNow => isArabic ? 'اطلب الآن' : 'Order Now';
  String get heroTitle => isArabic ? 'متعة البرجر تبدأ هنا' : 'WE GRILL FUN';
  String get heroLink {
    return isArabic
        ? 'اضغط هنا لعرض منيو سوبرانو'
        : 'click here to view soprano boxes';
  }

  String get offersCategory => isArabic ? 'عروض' : 'Offers';
  String get smashCategory => isArabic ? 'سماش' : 'Smash';
  String get chickenCategory => isArabic ? 'تشيكن' : 'Chicken';
  String get friesCategory => isArabic ? 'فرايز بوكس' : 'Fries Box';
  String get dessertsCategory => isArabic ? 'حلويات' : 'Desserts';
  String get drinksCategory => isArabic ? 'مشروبات' : 'Drinks';
  String get topSelling => isArabic ? 'الأكثر طلبًا' : 'Top Selling';
  String get fullMenu => isArabic ? 'المنيو الكامل' : 'Full Menu';
  String get viewFullMenu => isArabic ? 'عرض المنيو كامل' : 'View Full Menu';
  String categoryMenu(String category) {
    return isArabic ? 'منيو $category' : '${category.toUpperCase()} Menu';
  }

  String price(int value) => isArabic ? '$value جنيه' : 'EGP $value';
  String get selectedQuantityPrefix => isArabic ? 'العدد' : 'Qty';
  String addProduct(String name) => isArabic ? 'إضافة $name' : 'Add $name';
  String addedToCart(String name, int quantity) {
    return isArabic
        ? 'تمت إضافة $name. العدد الحالي: $quantity'
        : '$name added. Current quantity: $quantity';
  }

  String get cartDetails => isArabic ? 'تفاصيل السلة' : 'Cart Details';
  String get close => isArabic ? 'إغلاق' : 'Close';
  String get subtotal => isArabic ? 'الإجمالي المبدئي' : 'Subtotal';
  String get deliveryDetails => isArabic ? 'بيانات التوصيل' : 'Delivery Details';
  String get customerName => isArabic ? 'اسم العميل' : 'Customer name';
  String get customerPhone => isArabic ? 'رقم الموبايل' : 'Customer phone';
  String get addressField {
    return isArabic
        ? 'الشارع، العمارة، الدور، الشقة'
        : 'Street, building, floor, apartment';
  }

  String get orderNotes => isArabic ? 'ملاحظات الطلب (اختياري)' : 'Order notes (optional)';
  String get useExactLocation => isArabic ? 'استخدم موقعي الحالي' : 'Use exact location';
  String get detectingLocation {
    return isArabic ? 'جاري تحديد الموقع...' : 'Detecting exact location...';
  }

  String gpsAccuracy(String accuracy) {
    return isArabic ? 'دقة GPS تقريبًا $accuracy متر' : 'GPS +/- ${accuracy}m';
  }

  String get preparingOrder => isArabic ? 'جاري تجهيز الطلب...' : 'Preparing order...';
  String get sendOrderToWhatsApp {
    return isArabic ? 'إرسال الطلب على واتساب' : 'Send Order to WhatsApp';
  }

  String get emptyCart => isArabic ? 'السلة فارغة' : 'Your cart is empty';
  String get browseMenu => isArabic ? 'تصفح المنيو' : 'Browse Menu';
  String get requiredField => isArabic ? 'هذا الحقل مطلوب' : 'Required';
  String get invalidPhone {
    return isArabic ? 'اكتب رقم موبايل صحيح' : 'Enter a valid phone number';
  }

  String cartLinePrice(int price, int quantity) {
    return isArabic ? '$price جنيه x $quantity' : 'EGP $price x $quantity';
  }

  String get connectedTitle => isArabic ? 'متصل بالإنترنت' : 'Online';
  String get connectedMessage {
    return isArabic
        ? 'المنيو والعروض محدثة من السيرفر.'
        : 'Menu and offers are loaded from the server.';
  }

  String get offlineTitle => isArabic ? 'لا يوجد اتصال مستقر' : 'Connection issue';
  String get offlineMessage {
    return isArabic
        ? 'نعرض نسخة محفوظة من المنيو مؤقتًا. بعض الأسعار أو العروض قد لا تكون محدثة.'
        : 'Showing a saved menu for now. Some prices or offers may not be up to date.';
  }

  String get loadingMenuFailed {
    return isArabic
        ? 'تعذر تحميل المنيو الآن. حاول مرة أخرى بعد لحظات.'
        : 'Could not load the menu right now. Please try again shortly.';
  }

  String get locationDetected => isArabic ? 'تم تحديد الموقع' : 'Location detected';
  String get locationFailed {
    return isArabic
        ? 'لم نتمكن من تحديد موقعك. اكتب العنوان يدويًا.'
        : 'We could not detect your location. Please type the address manually.';
  }

  String get whatsAppFailed {
    return isArabic
        ? 'لم نتمكن من فتح واتساب. تأكد من تثبيته أو جرّب من موبايلك.'
        : 'Could not open WhatsApp. Please make sure it is installed or try from your phone.';
  }

  String get callFailed {
    return isArabic
        ? 'لم نتمكن من بدء المكالمة من هذا الجهاز.'
        : 'Could not start a phone call from this device.';
  }

  String get orderSent {
    return isArabic ? 'تم إرسال فاتورة الطلب على واتساب.' : 'Order invoice sent to WhatsApp.';
  }

  String featureSoon(String feature) {
    return isArabic ? '$feature ستكون متاحة قريبًا.' : '$feature will be available soon.';
  }

  String get customerAccounts => isArabic ? 'حسابات العملاء' : 'Customer accounts';
  String get unknownError {
    return isArabic
        ? 'حدث خطأ غير متوقع. حاول مرة أخرى.'
        : 'Something went wrong. Please try again.';
  }
}
