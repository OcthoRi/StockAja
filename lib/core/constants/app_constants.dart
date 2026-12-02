class AppConstants {
  static const String appName = 'StockAja';
  static const String appTagline = 'Kelola gudang dan kasir dalam satu aplikasi';
  static const double taxRate = 0.11;
  static const double wideBreakpoint = 900;
  static const String allCategories = 'Semua';
  static const int minPasswordLength = 6;
  static const int minIdentifierLength = 3;
  static const Duration splashDuration = Duration(milliseconds: 1800);
  static const Duration mockLatency = Duration(milliseconds: 900);

  static const List<String> productCategories = [
    allCategories,
    'Makanan',
    'Minuman',
    'Sembako',
    'Rumah Tangga',
  ];
}