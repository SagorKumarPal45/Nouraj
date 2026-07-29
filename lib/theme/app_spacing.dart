/// Spacing & radius tokens — use these instead of magic numbers.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;

  /// Screen horizontal padding (product spec: 20px).
  static const double screenH = xl;

  /// Card internal padding range.
  static const double card = lg;
  static const double cardLg = xl;

  /// Grid gutter.
  static const double gutter = md;
  static const double gutterLg = lg;
}

class AppRadius {
  AppRadius._();

  static const double chip = 12;
  static const double button = 12;
  static const double card = 20;
  static const double sheet = 28;
  static const double pill = 999;
  static const double loginButton = 16;
}
