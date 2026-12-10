import 'app_localizations.dart';

/// Stable IDs are shared with Android aliases and the asset generator.
abstract final class BrandIcons {
  static Map<String, String> get styles => {
    'official': appLocalizations.extraBrandOfficial,
    'classic': appLocalizations.extraBrandClassic,
    'aqua': appLocalizations.extraBrandAqua,
    'premium': appLocalizations.extraBrandPremium,
    'speed': appLocalizations.extraBrandSpeed,
    'sky': appLocalizations.extraBrandSky,
    'sunset': appLocalizations.extraBrandSunset,
    'blue_night': appLocalizations.extraBrandBlueNight,
  };

  // Sampled from the gradient and orbit accents in the bundled icon artwork.
  static const paletteSeeds = {
    'official': 0xFF007AD2,
    'classic': 0xFF0146CA,
    'aqua': 0xFF0195B0,
    'premium': 0xFFE746C1,
    'speed': 0xFF6E44DC,
    'sky': 0xFF78C2F8,
    'sunset': 0xFFF36D69,
    'blue_night': 0xFF01316C,
  };

  static Map<String, String> get notificationStyles => {
    'flow': appLocalizations.extraBrandOrbitF,
    'plain': appLocalizations.extraBrandMinimalF,
    'outline': appLocalizations.extraBrandOutlineF,
  };

  static String normalizeNotification(String style) =>
      notificationStyles.containsKey(style) ? style : 'flow';

  static String normalize(String style) =>
      styles.containsKey(style) ? style : 'official';

  static String label(String style) => styles[normalize(style)]!;

  static String asset(String style, bool dark) =>
      'assets/images/brand/brand_${normalize(style)}_${dark ? 'dark' : 'light'}.webp';
}
