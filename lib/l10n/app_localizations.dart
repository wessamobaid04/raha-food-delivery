import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// App display name.
  ///
  /// In ar, this message translates to:
  /// **'راحه'**
  String get appName;

  /// Short line under the app name on the splash screen.
  ///
  /// In ar, this message translates to:
  /// **'الشام سهرانة، وانت مرتاح.'**
  String get appTagline;

  /// No description provided for @commonCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get commonCancel;

  /// No description provided for @commonClose.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get commonClose;

  /// No description provided for @commonOk.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get commonOk;

  /// No description provided for @commonRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get commonRetry;

  /// No description provided for @commonBack.
  ///
  /// In ar, this message translates to:
  /// **'رجوع'**
  String get commonBack;

  /// No description provided for @commonSeeAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get commonSeeAll;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا بعودتك'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول برقم موبايلك أو بريدك الإلكتروني.'**
  String get loginSubtitle;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginButton;

  /// No description provided for @loginNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get loginNoAccount;

  /// No description provided for @loginCreateAccount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get loginCreateAccount;

  /// No description provided for @loginContinueAsGuest.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة كضيف'**
  String get loginContinueAsGuest;

  /// No description provided for @loginFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تسجيل الدخول'**
  String get loginFailedTitle;

  /// No description provided for @signupTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get signupTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابك خلال أقل من دقيقة.'**
  String get signupSubtitle;

  /// No description provided for @signupButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get signupButton;

  /// No description provided for @signupHaveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب بالفعل؟'**
  String get signupHaveAccount;

  /// No description provided for @signupFailedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إنشاء الحساب'**
  String get signupFailedTitle;

  /// No description provided for @signupPersonalSection.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات الشخصية'**
  String get signupPersonalSection;

  /// No description provided for @signupSecuritySection.
  ///
  /// In ar, this message translates to:
  /// **'الأمان'**
  String get signupSecuritySection;

  /// No description provided for @signupPasswordFooter.
  ///
  /// In ar, this message translates to:
  /// **'استخدم 6 أحرف على الأقل.'**
  String get signupPasswordFooter;

  /// No description provided for @fieldName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fieldName;

  /// No description provided for @fieldEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get fieldEmail;

  /// No description provided for @fieldPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get fieldPhone;

  /// No description provided for @fieldPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get fieldPassword;

  /// No description provided for @fieldConfirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get fieldConfirmPassword;

  /// No description provided for @showPassword.
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get hidePassword;

  /// No description provided for @validationNameRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسمك الكامل'**
  String get validationNameRequired;

  /// No description provided for @validationEmailRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل البريد الإلكتروني'**
  String get validationEmailRequired;

  /// No description provided for @validationEmailInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صحيحًا'**
  String get validationEmailInvalid;

  /// No description provided for @validationPhoneInvalid.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم موبايل صحيحًا'**
  String get validationPhoneInvalid;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordShort.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تتكون كلمة المرور من 6 أحرف على الأقل'**
  String get validationPasswordShort;

  /// No description provided for @validationPasswordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين'**
  String get validationPasswordMismatch;

  /// No description provided for @errorNetwork.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر الاتصال بالخادم. تحقّق من اتصالك بالإنترنت ثم حاول مجددًا.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In ar, this message translates to:
  /// **'استغرق الخادم وقتًا طويلًا للرد. حاول مرة أخرى.'**
  String get errorTimeout;

  /// No description provided for @errorUnexpected.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مرة أخرى.'**
  String get errorUnexpected;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل أو البريد أو كلمة المرور غير صحيحة.'**
  String get errorInvalidCredentials;

  /// No description provided for @tabHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get tabHome;

  /// No description provided for @tabStores.
  ///
  /// In ar, this message translates to:
  /// **'المتاجر'**
  String get tabStores;

  /// No description provided for @tabOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get tabOrders;

  /// No description provided for @tabAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get tabAccount;

  /// No description provided for @homeTitle.
  ///
  /// In ar, this message translates to:
  /// **'اكتشف'**
  String get homeTitle;

  /// Greeting under the Home large title.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا {name}، ماذا تشتهي اليوم؟'**
  String homeGreeting(String name);

  /// No description provided for @homeGreetingGuest.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تشتهي اليوم؟'**
  String get homeGreetingGuest;

  /// No description provided for @homeOffers.
  ///
  /// In ar, this message translates to:
  /// **'مختارات اليوم'**
  String get homeOffers;

  /// No description provided for @homeCategories.
  ///
  /// In ar, this message translates to:
  /// **'الأقسام'**
  String get homeCategories;

  /// No description provided for @homePopular.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر طلبًا'**
  String get homePopular;

  /// No description provided for @homeAllStores.
  ///
  /// In ar, this message translates to:
  /// **'جميع المتاجر'**
  String get homeAllStores;

  /// No description provided for @openAccount.
  ///
  /// In ar, this message translates to:
  /// **'فتح الحساب'**
  String get openAccount;

  /// No description provided for @searchPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن مطعم أو طبق'**
  String get searchPlaceholder;

  /// No description provided for @storesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المتاجر'**
  String get storesTitle;

  /// No description provided for @categoryAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get categoryAll;

  /// No description provided for @categoryRestaurants.
  ///
  /// In ar, this message translates to:
  /// **'مطاعم'**
  String get categoryRestaurants;

  /// No description provided for @categoryCafes.
  ///
  /// In ar, this message translates to:
  /// **'مقاهي'**
  String get categoryCafes;

  /// No description provided for @categorySweets.
  ///
  /// In ar, this message translates to:
  /// **'حلويات'**
  String get categorySweets;

  /// No description provided for @categoryHealthy.
  ///
  /// In ar, this message translates to:
  /// **'صحي'**
  String get categoryHealthy;

  /// No description provided for @storesNoResultsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get storesNoResultsTitle;

  /// No description provided for @storesNoResultsMessage.
  ///
  /// In ar, this message translates to:
  /// **'لم نعثر على ما يطابق «{query}». جرّب كلمة أخرى.'**
  String storesNoResultsMessage(String query);

  /// Hint under a store row when the search matched one of its dishes.
  ///
  /// In ar, this message translates to:
  /// **'يقدّم: {dish}'**
  String storesMatchedDish(String dish);

  /// No description provided for @deliveryTime.
  ///
  /// In ar, this message translates to:
  /// **'{min}–{max} دقيقة'**
  String deliveryTime(int min, int max);

  /// No description provided for @deliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'توصيل {fee}'**
  String deliveryFee(String fee);

  /// No description provided for @freeDelivery.
  ///
  /// In ar, this message translates to:
  /// **'توصيل مجاني'**
  String get freeDelivery;

  /// No description provided for @ratingCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا تقييمات} one{تقييم واحد} two{تقييمان} few{{count} تقييمات} many{{count} تقييمًا} other{{count} تقييم}}'**
  String ratingCount(int count);

  /// No description provided for @minimumOrder.
  ///
  /// In ar, this message translates to:
  /// **'الحد الأدنى {amount}'**
  String minimumOrder(String amount);

  /// Accessibility label for the add button on a menu item.
  ///
  /// In ar, this message translates to:
  /// **'إضافة {item} إلى السلة'**
  String addToCart(String item);

  /// No description provided for @increaseQuantity.
  ///
  /// In ar, this message translates to:
  /// **'زيادة الكمية'**
  String get increaseQuantity;

  /// No description provided for @decreaseQuantity.
  ///
  /// In ar, this message translates to:
  /// **'إنقاص الكمية'**
  String get decreaseQuantity;

  /// No description provided for @quantityValue.
  ///
  /// In ar, this message translates to:
  /// **'الكمية {count}'**
  String quantityValue(int count);

  /// No description provided for @newCartTitle.
  ///
  /// In ar, this message translates to:
  /// **'بدء سلة جديدة؟'**
  String get newCartTitle;

  /// No description provided for @newCartMessage.
  ///
  /// In ar, this message translates to:
  /// **'سلتك تحتوي على أصناف من «{currentStore}». هل تريد إفراغها والطلب من «{newStore}»؟'**
  String newCartMessage(String currentStore, String newStore);

  /// No description provided for @newCartConfirm.
  ///
  /// In ar, this message translates to:
  /// **'سلة جديدة'**
  String get newCartConfirm;

  /// No description provided for @viewCart.
  ///
  /// In ar, this message translates to:
  /// **'عرض السلة'**
  String get viewCart;

  /// No description provided for @cartTitle.
  ///
  /// In ar, this message translates to:
  /// **'السلة'**
  String get cartTitle;

  /// No description provided for @cartItemsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{لا أصناف} one{صنف واحد} two{صنفان} few{{count} أصناف} many{{count} صنفًا} other{{count} صنف}}'**
  String cartItemsCount(int count);

  /// No description provided for @cartEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سلتك فارغة'**
  String get cartEmptyTitle;

  /// No description provided for @cartEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'أضف بعض الأصناف من القائمة لتبدأ طلبك.'**
  String get cartEmptyMessage;

  /// No description provided for @cartSubtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي'**
  String get cartSubtotal;

  /// No description provided for @cartDeliveryFee.
  ///
  /// In ar, this message translates to:
  /// **'رسوم التوصيل'**
  String get cartDeliveryFee;

  /// No description provided for @cartTotal.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get cartTotal;

  /// No description provided for @cartPayment.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get cartPayment;

  /// No description provided for @cartCashOnDelivery.
  ///
  /// In ar, this message translates to:
  /// **'نقدًا عند الاستلام'**
  String get cartCashOnDelivery;

  /// No description provided for @cartPlaceOrder.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الطلب · {total}'**
  String cartPlaceOrder(String total);

  /// No description provided for @cartBelowMinimum.
  ///
  /// In ar, this message translates to:
  /// **'أضف بقيمة {amount} للوصول إلى الحد الأدنى للطلب.'**
  String cartBelowMinimum(String amount);

  /// No description provided for @orderPlacedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم استلام طلبك'**
  String get orderPlacedTitle;

  /// No description provided for @orderPlacedMessage.
  ///
  /// In ar, this message translates to:
  /// **'يقوم «{store}» بتحضير طلبك الآن. يمكنك متابعته من تبويب الطلبات.'**
  String orderPlacedMessage(String store);

  /// No description provided for @orderPlacedTrack.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الطلب'**
  String get orderPlacedTrack;

  /// No description provided for @ordersTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get ordersTitle;

  /// No description provided for @ordersEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات بعد'**
  String get ordersEmptyTitle;

  /// No description provided for @ordersEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح المتاجر واطلب وجبتك الأولى، وستظهر طلباتك هنا.'**
  String get ordersEmptyMessage;

  /// No description provided for @ordersBrowseStores.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح المتاجر'**
  String get ordersBrowseStores;

  /// No description provided for @ordersActive.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الحالية'**
  String get ordersActive;

  /// No description provided for @ordersPast.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات السابقة'**
  String get ordersPast;

  /// No description provided for @orderStatusPreparing.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحضير'**
  String get orderStatusPreparing;

  /// No description provided for @orderStatusOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق'**
  String get orderStatusOnTheWay;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التوصيل'**
  String get orderStatusDelivered;

  /// No description provided for @orderToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم، {time}'**
  String orderToday(String time);

  /// No description provided for @orderYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس، {time}'**
  String orderYesterday(String time);

  /// No description provided for @orderDate.
  ///
  /// In ar, this message translates to:
  /// **'{date}، {time}'**
  String orderDate(String date, String time);

  /// One line of an order summary, e.g. 'Shawarma ×2'.
  ///
  /// In ar, this message translates to:
  /// **'{name} ×{count}'**
  String orderLineSummary(String name, int count);

  /// Separator used when joining a list of items.
  ///
  /// In ar, this message translates to:
  /// **'، '**
  String get listSeparator;

  /// A price in Syrian pounds. The amount is already formatted.
  ///
  /// In ar, this message translates to:
  /// **'{amount} ل.س'**
  String price(String amount);

  /// No description provided for @accountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get accountTitle;

  /// No description provided for @accountGuestName.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get accountGuestName;

  /// No description provided for @accountGuestMessage.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول لحفظ بياناتك ومتابعة طلباتك من أي جهاز.'**
  String get accountGuestMessage;

  /// No description provided for @accountRewards.
  ///
  /// In ar, this message translates to:
  /// **'المكافآت'**
  String get accountRewards;

  /// No description provided for @accountPoints.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, zero{0 نقطة} one{نقطة واحدة} two{نقطتان} few{{count} نقاط} many{{count} نقطة} other{{count} نقطة}}'**
  String accountPoints(int count);

  /// No description provided for @accountWallet.
  ///
  /// In ar, this message translates to:
  /// **'محفظة راحه'**
  String get accountWallet;

  /// No description provided for @accountYourOrders.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get accountYourOrders;

  /// No description provided for @accountHelp.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة'**
  String get accountHelp;

  /// No description provided for @accountAbout.
  ///
  /// In ar, this message translates to:
  /// **'عن التطبيق'**
  String get accountAbout;

  /// No description provided for @accountSignOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get accountSignOut;

  /// No description provided for @accountSignOutConfirm.
  ///
  /// In ar, this message translates to:
  /// **'هل تريد تسجيل الخروج من حسابك؟'**
  String get accountSignOutConfirm;

  /// No description provided for @accountSignIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get accountSignIn;

  /// No description provided for @aboutMessage.
  ///
  /// In ar, this message translates to:
  /// **'الإصدار {version}\nتطبيق لطلب الطعام والقهوة من أفضل المطاعم والمقاهي في سوريا.'**
  String aboutMessage(String version);

  /// No description provided for @helpTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة'**
  String get helpTitle;

  /// No description provided for @helpTrackQuestion.
  ///
  /// In ar, this message translates to:
  /// **'كيف أتابع طلبي؟'**
  String get helpTrackQuestion;

  /// No description provided for @helpTrackAnswer.
  ///
  /// In ar, this message translates to:
  /// **'افتح تبويب «الطلبات» لمشاهدة حالة كل طلب، من التحضير حتى التوصيل.'**
  String get helpTrackAnswer;

  /// No description provided for @helpPaymentQuestion.
  ///
  /// In ar, this message translates to:
  /// **'ما طرق الدفع المتاحة؟'**
  String get helpPaymentQuestion;

  /// No description provided for @helpPaymentAnswer.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك حاليًا الدفع نقدًا عند استلام الطلب.'**
  String get helpPaymentAnswer;

  /// No description provided for @helpCartQuestion.
  ///
  /// In ar, this message translates to:
  /// **'هل يمكنني الطلب من أكثر من متجر؟'**
  String get helpCartQuestion;

  /// No description provided for @helpCartAnswer.
  ///
  /// In ar, this message translates to:
  /// **'تحتوي السلة على أصناف من متجر واحد في كل مرة، ويمكنك بدء سلة جديدة في أي وقت.'**
  String get helpCartAnswer;

  /// No description provided for @homeMorningLine1.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير،'**
  String get homeMorningLine1;

  /// No description provided for @homeMorningLine2.
  ///
  /// In ar, this message translates to:
  /// **'شو الفطور اليوم؟'**
  String get homeMorningLine2;

  /// No description provided for @homeDayLine1.
  ///
  /// In ar, this message translates to:
  /// **'وقت الغدا،'**
  String get homeDayLine1;

  /// No description provided for @homeDayLine2.
  ///
  /// In ar, this message translates to:
  /// **'وانت مرتاح.'**
  String get homeDayLine2;

  /// No description provided for @homeNightLine1.
  ///
  /// In ar, this message translates to:
  /// **'الشام سهرانة،'**
  String get homeNightLine1;

  /// No description provided for @homeNightLine2.
  ///
  /// In ar, this message translates to:
  /// **'وانت مرتاح.'**
  String get homeNightLine2;

  /// No description provided for @deliverTo.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل إلى'**
  String get deliverTo;

  /// No description provided for @defaultArea.
  ///
  /// In ar, this message translates to:
  /// **'ساحة الأمويين'**
  String get defaultArea;

  /// No description provided for @trackingPreparing.
  ///
  /// In ar, this message translates to:
  /// **'عم نحضّر طلبك'**
  String get trackingPreparing;

  /// No description provided for @trackingOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'طلبك عالطريق'**
  String get trackingOnTheWay;

  /// No description provided for @trackingRemaining.
  ///
  /// In ar, this message translates to:
  /// **'باقي حوالي {minutes} دقيقة · {store}'**
  String trackingRemaining(int minutes, String store);

  /// Abbreviation for minutes under the number in the tracking ring.
  ///
  /// In ar, this message translates to:
  /// **'د'**
  String get trackingMinutesShort;

  /// No description provided for @accountLanguage.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get accountLanguage;

  /// No description provided for @languageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @orderNow.
  ///
  /// In ar, this message translates to:
  /// **'اطلب'**
  String get orderNow;

  /// No description provided for @switchToDark.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الداكن'**
  String get switchToDark;

  /// No description provided for @switchToLight.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الفاتح'**
  String get switchToLight;

  /// No description provided for @loginWithPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الموبايل'**
  String get loginWithPhone;

  /// No description provided for @loginWithEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get loginWithEmail;

  /// No description provided for @fieldEmailOptional.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني (اختياري)'**
  String get fieldEmailOptional;

  /// No description provided for @chooseCountry.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدولة'**
  String get chooseCountry;

  /// No description provided for @searchCountry.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن دولة'**
  String get searchCountry;

  /// No description provided for @errorPhoneTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا الرقم مسجّل من قبل. جرّب تسجيل الدخول.'**
  String get errorPhoneTaken;

  /// No description provided for @errorEmailTaken.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مسجّل من قبل. جرّب تسجيل الدخول.'**
  String get errorEmailTaken;

  /// No description provided for @errorTooManyAttempts.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر بضع دقائق ثم حاول مجددًا.'**
  String get errorTooManyAttempts;

  /// No description provided for @cartAddress.
  ///
  /// In ar, this message translates to:
  /// **'عنوان التوصيل'**
  String get cartAddress;

  /// No description provided for @cartAddressPlaceholder.
  ///
  /// In ar, this message translates to:
  /// **'الحي، الشارع، البناء والطابق'**
  String get cartAddressPlaceholder;

  /// No description provided for @cartAddressMissing.
  ///
  /// In ar, this message translates to:
  /// **'أضف عنوان التوصيل لتأكيد الطلب.'**
  String get cartAddressMissing;

  /// No description provided for @orderCancelButton.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب'**
  String get orderCancelButton;

  /// No description provided for @orderCancelConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الطلب؟'**
  String get orderCancelConfirmTitle;

  /// No description provided for @orderCancelConfirmMessage.
  ///
  /// In ar, this message translates to:
  /// **'لن تتمكن من التراجع عن هذا الإجراء.'**
  String get orderCancelConfirmMessage;

  /// No description provided for @orderSaveAddressButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ العنوان'**
  String get orderSaveAddressButton;

  /// No description provided for @orderCannotModifyOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'طلبك في الطريق إليك، ولم يعد بالإمكان تعديله أو إلغاؤه.'**
  String get orderCannotModifyOnTheWay;

  /// No description provided for @orderCannotModifyDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم توصيل هذا الطلب.'**
  String get orderCannotModifyDelivered;

  /// No description provided for @orderCannotModifyCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء هذا الطلب.'**
  String get orderCannotModifyCancelled;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get orderStatusCancelled;

  /// No description provided for @orderNoAddress.
  ///
  /// In ar, this message translates to:
  /// **'لم يُحدَّد عنوان توصيل'**
  String get orderNoAddress;

  /// No description provided for @orderItemsLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأصناف'**
  String get orderItemsLabel;

  /// No description provided for @orderCancelKeep.
  ///
  /// In ar, this message translates to:
  /// **'الإبقاء على الطلب'**
  String get orderCancelKeep;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
