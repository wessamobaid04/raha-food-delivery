// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Raha';

  @override
  String get appTagline => 'Damascus is up late. You relax.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonOk => 'OK';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSeeAll => 'See all';

  @override
  String get loginTitle => 'Welcome back';

  @override
  String get loginSubtitle => 'Sign in with your phone number or your email.';

  @override
  String get loginButton => 'Sign in';

  @override
  String get loginNoAccount => 'Don\'t have an account?';

  @override
  String get loginCreateAccount => 'Create account';

  @override
  String get loginContinueAsGuest => 'Continue as guest';

  @override
  String get loginFailedTitle => 'Couldn\'t sign in';

  @override
  String get signupTitle => 'Create account';

  @override
  String get signupSubtitle => 'Set up your account in under a minute.';

  @override
  String get signupButton => 'Create account';

  @override
  String get signupHaveAccount => 'Already have an account?';

  @override
  String get signupFailedTitle => 'Couldn\'t create the account';

  @override
  String get signupPersonalSection => 'Personal details';

  @override
  String get signupSecuritySection => 'Security';

  @override
  String get signupPasswordFooter => 'Use at least 6 characters.';

  @override
  String get fieldName => 'Full name';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPhone => 'Phone number';

  @override
  String get fieldPassword => 'Password';

  @override
  String get fieldConfirmPassword => 'Confirm password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get validationNameRequired => 'Enter your full name';

  @override
  String get validationEmailRequired => 'Enter your email';

  @override
  String get validationEmailInvalid => 'Enter a valid email';

  @override
  String get validationPhoneInvalid => 'Enter a valid phone number';

  @override
  String get validationPasswordRequired => 'Enter your password';

  @override
  String get validationPasswordShort =>
      'Your password needs at least 6 characters';

  @override
  String get validationPasswordMismatch => 'The passwords don\'t match';

  @override
  String get errorNetwork =>
      'Couldn\'t reach the server. Check your connection and try again.';

  @override
  String get errorTimeout => 'The server took too long to respond. Try again.';

  @override
  String get errorUnexpected => 'Something went wrong. Try again.';

  @override
  String get errorInvalidCredentials =>
      'The phone number, email or password is incorrect.';

  @override
  String get tabHome => 'Home';

  @override
  String get tabStores => 'Stores';

  @override
  String get tabOrders => 'Orders';

  @override
  String get tabAccount => 'Account';

  @override
  String get homeTitle => 'Discover';

  @override
  String homeGreeting(String name) {
    return 'Hi $name, what are you craving?';
  }

  @override
  String get homeGreetingGuest => 'What are you craving?';

  @override
  String get homeOffers => 'Today\'s picks';

  @override
  String get homeCategories => 'Categories';

  @override
  String get homePopular => 'Most ordered';

  @override
  String get homeAllStores => 'All stores';

  @override
  String get openAccount => 'Open account';

  @override
  String get searchPlaceholder => 'Search restaurants or dishes';

  @override
  String get storesTitle => 'Stores';

  @override
  String get categoryAll => 'All';

  @override
  String get categoryRestaurants => 'Restaurants';

  @override
  String get categoryCafes => 'Cafés';

  @override
  String get categorySweets => 'Sweets';

  @override
  String get categoryHealthy => 'Healthy';

  @override
  String get storesNoResultsTitle => 'No results';

  @override
  String storesNoResultsMessage(String query) {
    return 'Nothing matches “$query”. Try another word.';
  }

  @override
  String storesMatchedDish(String dish) {
    return 'Serves: $dish';
  }

  @override
  String deliveryTime(int min, int max) {
    return '$min–$max min';
  }

  @override
  String deliveryFee(String fee) {
    return '$fee delivery';
  }

  @override
  String get freeDelivery => 'Free delivery';

  @override
  String ratingCount(int count) {
    final intl.NumberFormat countNumberFormat = intl
        .NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ratings',
      one: '1 rating',
      zero: 'No ratings',
    );
    return '$_temp0';
  }

  @override
  String minimumOrder(String amount) {
    return 'Minimum $amount';
  }

  @override
  String addToCart(String item) {
    return 'Add $item to cart';
  }

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String quantityValue(int count) {
    return 'Quantity $count';
  }

  @override
  String get newCartTitle => 'Start a new cart?';

  @override
  String newCartMessage(String currentStore, String newStore) {
    return 'Your cart has items from “$currentStore”. Empty it and order from “$newStore”?';
  }

  @override
  String get newCartConfirm => 'New cart';

  @override
  String get viewCart => 'View cart';

  @override
  String get cartTitle => 'Cart';

  @override
  String cartItemsCount(int count) {
    final intl.NumberFormat countNumberFormat = intl
        .NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyMessage =>
      'Add a few items from the menu to start your order.';

  @override
  String get cartSubtotal => 'Subtotal';

  @override
  String get cartDeliveryFee => 'Delivery fee';

  @override
  String get cartTotal => 'Total';

  @override
  String get cartPayment => 'Payment method';

  @override
  String get cartCashOnDelivery => 'Cash on delivery';

  @override
  String cartPlaceOrder(String total) {
    return 'Place order · $total';
  }

  @override
  String cartBelowMinimum(String amount) {
    return 'Add $amount more to reach the minimum order.';
  }

  @override
  String get orderPlacedTitle => 'Order received';

  @override
  String orderPlacedMessage(String store) {
    return '“$store” is preparing your order. Follow it in the Orders tab.';
  }

  @override
  String get orderPlacedTrack => 'Track order';

  @override
  String get ordersTitle => 'Your orders';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyMessage =>
      'Browse the stores and place your first order. It will show up here.';

  @override
  String get ordersBrowseStores => 'Browse stores';

  @override
  String get ordersActive => 'Current orders';

  @override
  String get ordersPast => 'Past orders';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusOnTheWay => 'On the way';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String orderToday(String time) {
    return 'Today, $time';
  }

  @override
  String orderYesterday(String time) {
    return 'Yesterday, $time';
  }

  @override
  String orderDate(String date, String time) {
    return '$date, $time';
  }

  @override
  String orderLineSummary(String name, int count) {
    return '$name ×$count';
  }

  @override
  String get listSeparator => ', ';

  @override
  String price(String amount) {
    return '$amount SYP';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get accountGuestName => 'Guest';

  @override
  String get accountGuestMessage =>
      'Sign in to save your details and follow your orders on any device.';

  @override
  String get accountRewards => 'Rewards';

  @override
  String accountPoints(int count) {
    final intl.NumberFormat countNumberFormat = intl
        .NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString points',
      one: '1 point',
    );
    return '$_temp0';
  }

  @override
  String get accountWallet => 'Raha wallet';

  @override
  String get accountYourOrders => 'Your orders';

  @override
  String get accountHelp => 'Help';

  @override
  String get accountAbout => 'About';

  @override
  String get accountSignOut => 'Sign out';

  @override
  String get accountSignOutConfirm => 'Sign out of your account?';

  @override
  String get accountSignIn => 'Sign in';

  @override
  String aboutMessage(String version) {
    return 'Version $version\nOrder food and coffee from the best restaurants and cafés in Syria.';
  }

  @override
  String get helpTitle => 'Help';

  @override
  String get helpTrackQuestion => 'How do I track my order?';

  @override
  String get helpTrackAnswer =>
      'Open the Orders tab to see each order’s status, from preparing to delivered.';

  @override
  String get helpPaymentQuestion => 'How can I pay?';

  @override
  String get helpPaymentAnswer =>
      'For now you can pay in cash when your order arrives.';

  @override
  String get helpCartQuestion => 'Can I order from more than one store?';

  @override
  String get helpCartAnswer =>
      'A cart holds items from one store at a time. You can start a new cart whenever you like.';

  @override
  String get homeMorningLine1 => 'Good morning.';

  @override
  String get homeMorningLine2 => 'What\'s for breakfast?';

  @override
  String get homeDayLine1 => 'It\'s lunchtime.';

  @override
  String get homeDayLine2 => 'You relax.';

  @override
  String get homeNightLine1 => 'Damascus is up late.';

  @override
  String get homeNightLine2 => 'You relax.';

  @override
  String get deliverTo => 'Deliver to';

  @override
  String get defaultArea => 'Umayyad Square';

  @override
  String get trackingPreparing => 'Preparing your order';

  @override
  String get trackingOnTheWay => 'Your order is on the way';

  @override
  String trackingRemaining(int minutes, String store) {
    return 'About $minutes min left · $store';
  }

  @override
  String get trackingMinutesShort => 'min';

  @override
  String get accountLanguage => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get orderNow => 'Order';

  @override
  String get switchToDark => 'Dark mode';

  @override
  String get switchToLight => 'Light mode';

  @override
  String get loginWithPhone => 'Phone number';

  @override
  String get loginWithEmail => 'Email';

  @override
  String get fieldEmailOptional => 'Email (optional)';

  @override
  String get chooseCountry => 'Choose country';

  @override
  String get searchCountry => 'Search countries';

  @override
  String get errorPhoneTaken =>
      'This number already has an account. Try signing in.';

  @override
  String get errorEmailTaken =>
      'This email already has an account. Try signing in.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Wait a few minutes and try again.';

  @override
  String get cartAddress => 'Delivery address';

  @override
  String get cartAddressPlaceholder => 'Area, street, building and floor';

  @override
  String get cartAddressMissing => 'Add a delivery address to place the order.';

  @override
  String get orderCancelButton => 'Cancel order';

  @override
  String get orderCancelConfirmTitle => 'Cancel this order?';

  @override
  String get orderCancelConfirmMessage => 'This can\'t be undone.';

  @override
  String get orderSaveAddressButton => 'Save address';

  @override
  String get orderCannotModifyOnTheWay =>
      'Your order is on its way and can no longer be changed or cancelled.';

  @override
  String get orderCannotModifyDelivered => 'This order has been delivered.';

  @override
  String get orderCannotModifyCancelled => 'This order was cancelled.';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderNoAddress => 'No delivery address set';

  @override
  String get orderItemsLabel => 'Items';

  @override
  String get orderCancelKeep => 'Keep order';
}
