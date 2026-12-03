import "package:material_ui/material_ui.dart";

class AppStrings {
  final Locale locale;
  const AppStrings(this.locale);

  bool get isGerman => locale.languageCode == 'de';

  static AppStrings of(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context) ?? const Locale('en');
    return AppStrings(locale);
  }

  String get appTitle => isGerman ? 'Essensbestellung' : 'Food Ordering App';
  String get homeTitle => isGerman ? 'Startseite' : 'Home';
  String get searchHint => isGerman
      ? 'Nach Gerichten oder Restaurants suchen...'
      : 'Search dishes or restaurants...';
  String get popularNow => isGerman ? 'Jetzt beliebt' : 'Popular Now';
  String get restaurants => isGerman ? 'Restaurants' : 'Restaurants';
  String get filters => isGerman ? 'Filter' : 'Filters';
  String get vegOnly => isGerman ? 'Nur vegetarisch' : 'Veg Only';
  String get apply => isGerman ? 'Anwenden' : 'Apply';
  String get clear => isGerman ? 'Zurücksetzen' : 'Clear';
  String get language => isGerman ? 'Sprache' : 'Language';

  String get loginTitle => isGerman ? 'Anmelden' : 'Sign In';
  String get signupTitle => isGerman ? 'Konto erstellen' : 'Create Account';
  String get welcomeBack => isGerman
      ? 'Willkommen zurück! Melde dich an, um fortzufahren.'
      : 'Welcome back! Sign in to continue.';
  String get createAccountSubtitle => isGerman
      ? 'Registriere dich, um Essen zu bestellen.'
      : 'Sign up to start ordering delicious food.';
  String get nameLabel => isGerman ? 'Vollständiger Name' : 'Full Name';
  String get emailLabel => isGerman ? 'E-Mail-Adresse' : 'Email Address';
  String get passwordLabel => isGerman ? 'Passwort' : 'Password';
  String get signInButton => isGerman ? 'Anmelden' : 'Sign In';
  String get signUpButton => isGerman ? 'Registrieren' : 'Sign Up';
  String get noAccountPrompt =>
      isGerman ? 'Noch kein Konto? ' : "Don't have an account? ";
  String get haveAccountPrompt =>
      isGerman ? 'Schon ein Konto? ' : 'Already have an account? ';
  String get switchToSignup => isGerman ? 'Registrieren' : 'Sign Up';
  String get switchToLogin => isGerman ? 'Anmelden' : 'Sign In';
  String get fieldRequired =>
      isGerman ? 'Dieses Feld ist erforderlich' : 'This field is required';
  String get invalidEmail => isGerman
      ? 'Bitte gib eine gültige E-Mail ein'
      : 'Please enter a valid email';
  String get shortPassword => isGerman
      ? 'Mindestens 6 Zeichen erforderlich'
      : 'At least 6 characters required';

  String get checkoutTitle => isGerman ? 'Kasse' : 'Checkout';
  String get deliveryDetails => isGerman ? 'Lieferdetails' : 'Delivery Details';
  String get phoneLabel => isGerman ? 'Telefonnummer' : 'Phone Number';
  String get streetAddressLabel =>
      isGerman ? 'Straße und Hausnummer' : 'Street & House Number';
  String get cityPostalLabel =>
      isGerman ? 'Postleitzahl und Stadt' : 'Postal Code & City';
  String get deliveryNoteLabel =>
      isGerman ? 'Lieferhinweis (optional)' : 'Delivery Note (optional)';
  String get confirmOrder =>
      isGerman ? 'Bestellung bestätigen' : 'Confirm Order';
  String get orderConfirmed =>
      isGerman ? 'Bestellung aufgegeben!' : 'Order Placed!';

  String get paymentMethodLabel =>
      isGerman ? 'Zahlungsmethode' : 'Payment Method';

  String get paymentCard =>
      isGerman ? 'Kredit- / Debitkarte' : 'Credit / Debit Card';

  String get paymentCashOnDelivery =>
      isGerman ? 'Barzahlung bei Lieferung' : 'Cash on Delivery';

  String get paymentDigitalWallet =>
      isGerman ? 'Digitales Wallet' : 'Digital Wallet';

  String get profileTitle => isGerman ? 'Profil' : 'Profile';
  String get ordersHistory => isGerman ? 'Bestellungen' : 'Orders History';
  String get favorites => isGerman ? 'Favoriten' : 'Favorites';
  String get search => isGerman ? 'Suche' : 'Search';
  String get deliveryAddress => isGerman ? 'Lieferadresse' : 'Delivery Address';
  String get savedAddressSubtitle => isGerman
      ? 'Standardadresse für Bestellungen'
      : 'Default address for deliveries';
  String get editProfile => isGerman ? 'Profil bearbeiten' : 'Edit Profile';
  String get logout => isGerman ? 'Abmelden' : 'Log Out';
  String get english => isGerman ? 'Englisch' : 'English';
  String get german => isGerman ? 'Deutsch' : 'German';

  String get allOrders => isGerman ? 'Alle' : 'All';
  String get inProgressOrders => isGerman ? 'In Bearbeitung' : 'In Progress';
  String get deliveredOrders => isGerman ? 'Geliefert' : 'Delivered';
  String get noOrdersFound =>
      isGerman ? 'Keine Bestellungen gefunden' : 'No orders found';
  String get viewDetails => isGerman ? 'Details ansehen' : 'View Details';

  // admin screen 
  String get adminDashboard =>
    isGerman ? 'Admin-Dashboard' : 'Admin Dashboard';
String get manageOrders =>
    isGerman ? 'Bestellungen verwalten' : 'Manage Orders';
String get manageMenu => isGerman ? 'Menü verwalten' : 'Manage Menu';
String get totalOrders =>
    isGerman ? 'Bestellungen gesamt' : 'Total Orders';
String get totalRevenue => isGerman ? 'Umsatz gesamt' : 'Total Revenue';
String get nextStatus => isGerman ? 'Nächster Status' : 'Next Status';
}
