// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'راحه';

  @override
  String get appTagline => 'الشام سهرانة، وانت مرتاح.';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonClose => 'إغلاق';

  @override
  String get commonOk => 'حسنًا';

  @override
  String get commonRetry => 'إعادة المحاولة';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonSeeAll => 'عرض الكل';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول برقم موبايلك أو بريدك الإلكتروني.';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginNoAccount => 'ليس لديك حساب؟';

  @override
  String get loginCreateAccount => 'إنشاء حساب';

  @override
  String get loginContinueAsGuest => 'المتابعة كضيف';

  @override
  String get loginFailedTitle => 'تعذّر تسجيل الدخول';

  @override
  String get signupTitle => 'إنشاء حساب';

  @override
  String get signupSubtitle => 'أنشئ حسابك خلال أقل من دقيقة.';

  @override
  String get signupButton => 'إنشاء الحساب';

  @override
  String get signupHaveAccount => 'لديك حساب بالفعل؟';

  @override
  String get signupFailedTitle => 'تعذّر إنشاء الحساب';

  @override
  String get signupPersonalSection => 'المعلومات الشخصية';

  @override
  String get signupSecuritySection => 'الأمان';

  @override
  String get signupPasswordFooter => 'استخدم 6 أحرف على الأقل.';

  @override
  String get fieldName => 'الاسم الكامل';

  @override
  String get fieldEmail => 'البريد الإلكتروني';

  @override
  String get fieldPhone => 'رقم الموبايل';

  @override
  String get fieldPassword => 'كلمة المرور';

  @override
  String get fieldConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get validationNameRequired => 'أدخل اسمك الكامل';

  @override
  String get validationEmailRequired => 'أدخل البريد الإلكتروني';

  @override
  String get validationEmailInvalid => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get validationPhoneInvalid => 'أدخل رقم موبايل صحيحًا';

  @override
  String get validationPasswordRequired => 'أدخل كلمة المرور';

  @override
  String get validationPasswordShort =>
      'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل';

  @override
  String get validationPasswordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get errorNetwork =>
      'تعذّر الاتصال بالخادم. تحقّق من اتصالك بالإنترنت ثم حاول مجددًا.';

  @override
  String get errorTimeout => 'استغرق الخادم وقتًا طويلًا للرد. حاول مرة أخرى.';

  @override
  String get errorUnexpected => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get errorInvalidCredentials =>
      'رقم الموبايل أو البريد أو كلمة المرور غير صحيحة.';

  @override
  String get tabHome => 'الرئيسية';

  @override
  String get tabStores => 'المتاجر';

  @override
  String get tabOrders => 'الطلبات';

  @override
  String get tabAccount => 'حسابي';

  @override
  String get homeTitle => 'اكتشف';

  @override
  String homeGreeting(String name) {
    return 'أهلًا $name، ماذا تشتهي اليوم؟';
  }

  @override
  String get homeGreetingGuest => 'ماذا تشتهي اليوم؟';

  @override
  String get homeOffers => 'مختارات اليوم';

  @override
  String get homeCategories => 'الأقسام';

  @override
  String get homePopular => 'الأكثر طلبًا';

  @override
  String get homeAllStores => 'جميع المتاجر';

  @override
  String get openAccount => 'فتح الحساب';

  @override
  String get searchPlaceholder => 'ابحث عن مطعم أو طبق';

  @override
  String get storesTitle => 'المتاجر';

  @override
  String get categoryAll => 'الكل';

  @override
  String get categoryRestaurants => 'مطاعم';

  @override
  String get categoryCafes => 'مقاهي';

  @override
  String get categorySweets => 'حلويات';

  @override
  String get categoryHealthy => 'صحي';

  @override
  String get storesNoResultsTitle => 'لا توجد نتائج';

  @override
  String storesNoResultsMessage(String query) {
    return 'لم نعثر على ما يطابق «$query». جرّب كلمة أخرى.';
  }

  @override
  String storesMatchedDish(String dish) {
    return 'يقدّم: $dish';
  }

  @override
  String deliveryTime(int min, int max) {
    return '$min–$max دقيقة';
  }

  @override
  String deliveryFee(String fee) {
    return 'توصيل $fee';
  }

  @override
  String get freeDelivery => 'توصيل مجاني';

  @override
  String ratingCount(int count) {
    final intl.NumberFormat countNumberFormat = intl
        .NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString تقييم',
      many: '$countString تقييمًا',
      few: '$countString تقييمات',
      two: 'تقييمان',
      one: 'تقييم واحد',
      zero: 'لا تقييمات',
    );
    return '$_temp0';
  }

  @override
  String minimumOrder(String amount) {
    return 'الحد الأدنى $amount';
  }

  @override
  String addToCart(String item) {
    return 'إضافة $item إلى السلة';
  }

  @override
  String get increaseQuantity => 'زيادة الكمية';

  @override
  String get decreaseQuantity => 'إنقاص الكمية';

  @override
  String quantityValue(int count) {
    return 'الكمية $count';
  }

  @override
  String get newCartTitle => 'بدء سلة جديدة؟';

  @override
  String newCartMessage(String currentStore, String newStore) {
    return 'سلتك تحتوي على أصناف من «$currentStore». هل تريد إفراغها والطلب من «$newStore»؟';
  }

  @override
  String get newCartConfirm => 'سلة جديدة';

  @override
  String get viewCart => 'عرض السلة';

  @override
  String get cartTitle => 'السلة';

  @override
  String cartItemsCount(int count) {
    final intl.NumberFormat countNumberFormat = intl
        .NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString صنف',
      many: '$countString صنفًا',
      few: '$countString أصناف',
      two: 'صنفان',
      one: 'صنف واحد',
      zero: 'لا أصناف',
    );
    return '$_temp0';
  }

  @override
  String get cartEmptyTitle => 'سلتك فارغة';

  @override
  String get cartEmptyMessage => 'أضف بعض الأصناف من القائمة لتبدأ طلبك.';

  @override
  String get cartSubtotal => 'المجموع الفرعي';

  @override
  String get cartDeliveryFee => 'رسوم التوصيل';

  @override
  String get cartTotal => 'الإجمالي';

  @override
  String get cartPayment => 'طريقة الدفع';

  @override
  String get cartCashOnDelivery => 'نقدًا عند الاستلام';

  @override
  String cartPlaceOrder(String total) {
    return 'تأكيد الطلب · $total';
  }

  @override
  String cartBelowMinimum(String amount) {
    return 'أضف بقيمة $amount للوصول إلى الحد الأدنى للطلب.';
  }

  @override
  String get orderPlacedTitle => 'تم استلام طلبك';

  @override
  String orderPlacedMessage(String store) {
    return 'يقوم «$store» بتحضير طلبك الآن. يمكنك متابعته من تبويب الطلبات.';
  }

  @override
  String get orderPlacedTrack => 'متابعة الطلب';

  @override
  String get ordersTitle => 'طلباتي';

  @override
  String get ordersEmptyTitle => 'لا توجد طلبات بعد';

  @override
  String get ordersEmptyMessage =>
      'تصفّح المتاجر واطلب وجبتك الأولى، وستظهر طلباتك هنا.';

  @override
  String get ordersBrowseStores => 'تصفّح المتاجر';

  @override
  String get ordersActive => 'الطلبات الحالية';

  @override
  String get ordersPast => 'الطلبات السابقة';

  @override
  String get orderStatusPreparing => 'قيد التحضير';

  @override
  String get orderStatusOnTheWay => 'في الطريق';

  @override
  String get orderStatusDelivered => 'تم التوصيل';

  @override
  String orderToday(String time) {
    return 'اليوم، $time';
  }

  @override
  String orderYesterday(String time) {
    return 'أمس، $time';
  }

  @override
  String orderDate(String date, String time) {
    return '$date، $time';
  }

  @override
  String orderLineSummary(String name, int count) {
    return '$name ×$count';
  }

  @override
  String get listSeparator => '، ';

  @override
  String price(String amount) {
    return '$amount ل.س';
  }

  @override
  String get accountTitle => 'حسابي';

  @override
  String get accountGuestName => 'ضيف';

  @override
  String get accountGuestMessage =>
      'سجّل الدخول لحفظ بياناتك ومتابعة طلباتك من أي جهاز.';

  @override
  String get accountRewards => 'المكافآت';

  @override
  String accountPoints(int count) {
    final intl.NumberFormat countNumberFormat = intl
        .NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString نقطة',
      many: '$countString نقطة',
      few: '$countString نقاط',
      two: 'نقطتان',
      one: 'نقطة واحدة',
      zero: '0 نقطة',
    );
    return '$_temp0';
  }

  @override
  String get accountWallet => 'محفظة راحه';

  @override
  String get accountYourOrders => 'طلباتي';

  @override
  String get accountHelp => 'المساعدة';

  @override
  String get accountAbout => 'عن التطبيق';

  @override
  String get accountSignOut => 'تسجيل الخروج';

  @override
  String get accountSignOutConfirm => 'هل تريد تسجيل الخروج من حسابك؟';

  @override
  String get accountSignIn => 'تسجيل الدخول';

  @override
  String aboutMessage(String version) {
    return 'الإصدار $version\nتطبيق لطلب الطعام والقهوة من أفضل المطاعم والمقاهي في سوريا.';
  }

  @override
  String get helpTitle => 'المساعدة';

  @override
  String get helpTrackQuestion => 'كيف أتابع طلبي؟';

  @override
  String get helpTrackAnswer =>
      'افتح تبويب «الطلبات» لمشاهدة حالة كل طلب، من التحضير حتى التوصيل.';

  @override
  String get helpPaymentQuestion => 'ما طرق الدفع المتاحة؟';

  @override
  String get helpPaymentAnswer => 'يمكنك حاليًا الدفع نقدًا عند استلام الطلب.';

  @override
  String get helpCartQuestion => 'هل يمكنني الطلب من أكثر من متجر؟';

  @override
  String get helpCartAnswer =>
      'تحتوي السلة على أصناف من متجر واحد في كل مرة، ويمكنك بدء سلة جديدة في أي وقت.';

  @override
  String get homeMorningLine1 => 'صباح الخير،';

  @override
  String get homeMorningLine2 => 'شو الفطور اليوم؟';

  @override
  String get homeDayLine1 => 'وقت الغدا،';

  @override
  String get homeDayLine2 => 'وانت مرتاح.';

  @override
  String get homeNightLine1 => 'الشام سهرانة،';

  @override
  String get homeNightLine2 => 'وانت مرتاح.';

  @override
  String get deliverTo => 'التوصيل إلى';

  @override
  String get defaultArea => 'ساحة الأمويين';

  @override
  String get trackingPreparing => 'عم نحضّر طلبك';

  @override
  String get trackingOnTheWay => 'طلبك عالطريق';

  @override
  String trackingRemaining(int minutes, String store) {
    return 'باقي حوالي $minutes دقيقة · $store';
  }

  @override
  String get trackingMinutesShort => 'د';

  @override
  String get accountLanguage => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get orderNow => 'اطلب';

  @override
  String get switchToDark => 'الوضع الداكن';

  @override
  String get switchToLight => 'الوضع الفاتح';

  @override
  String get loginWithPhone => 'رقم الموبايل';

  @override
  String get loginWithEmail => 'البريد الإلكتروني';

  @override
  String get fieldEmailOptional => 'البريد الإلكتروني (اختياري)';

  @override
  String get chooseCountry => 'اختر الدولة';

  @override
  String get searchCountry => 'ابحث عن دولة';

  @override
  String get errorPhoneTaken => 'هذا الرقم مسجّل من قبل. جرّب تسجيل الدخول.';

  @override
  String get errorEmailTaken => 'هذا البريد مسجّل من قبل. جرّب تسجيل الدخول.';

  @override
  String get errorTooManyAttempts =>
      'محاولات كثيرة. انتظر بضع دقائق ثم حاول مجددًا.';

  @override
  String get cartAddress => 'عنوان التوصيل';

  @override
  String get cartAddressPlaceholder => 'الحي، الشارع، البناء والطابق';

  @override
  String get cartAddressMissing => 'أضف عنوان التوصيل لتأكيد الطلب.';

  @override
  String get orderCancelButton => 'إلغاء الطلب';

  @override
  String get orderCancelConfirmTitle => 'إلغاء الطلب؟';

  @override
  String get orderCancelConfirmMessage => 'لن تتمكن من التراجع عن هذا الإجراء.';

  @override
  String get orderSaveAddressButton => 'حفظ العنوان';

  @override
  String get orderCannotModifyOnTheWay =>
      'طلبك في الطريق إليك، ولم يعد بالإمكان تعديله أو إلغاؤه.';

  @override
  String get orderCannotModifyDelivered => 'تم توصيل هذا الطلب.';

  @override
  String get orderCannotModifyCancelled => 'تم إلغاء هذا الطلب.';

  @override
  String get orderStatusCancelled => 'ملغى';

  @override
  String get orderNoAddress => 'لم يُحدَّد عنوان توصيل';

  @override
  String get orderItemsLabel => 'الأصناف';

  @override
  String get orderCancelKeep => 'الإبقاء على الطلب';
}
