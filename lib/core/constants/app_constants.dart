class AppConstants {
  static const String appName = 'FinTrack';
  static const String hiveTransactionsBox = 'transactions';
  static const String hiveAccountsBox = 'accounts';
  static const String hiveBudgetsBox = 'budgets';
  static const String hiveTransfersBox = 'transfers';
  static const String hiveSettingsBox = 'settings';
  static const String prefsOnboardingDone = 'onboarding_done';
  static const String prefsThemeMode = 'theme_mode';
  static const String prefsCurrency = 'currency';
  static const String prefsAuthEnabled = 'auth_enabled';
  static const String prefsUserEmail = 'user_email';
  static const String prefsUserName = 'user_name';
  static const String prefsBiometricEnabled = 'biometric_enabled';
  static const String prefsDataSeeded = 'data_seeded';

  static const List<String> supportedCurrencies = [
    'USD', 'EUR', 'GBP', 'NGN', 'KES', 'GHS', 'ZAR', 'INR', 'JPY', 'CAD',
  ];

  static const Map<String, String> currencySymbols = {
    'USD': '\$',
    'EUR': '€',
    'GBP': '£',
    'NGN': '₦',
    'KES': 'KSh',
    'GHS': 'GH₵',
    'ZAR': 'R',
    'INR': '₹',
    'JPY': '¥',
    'CAD': 'C\$',
  };
}
