import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';

/// Service for managing app localization and language settings
class LocalizationService {
  static const String _languageCodeKey = 'language_code';
  static const String _defaultLanguageCode = 'es'; // Spanish as default for Latin America
  
  static LocalizationService? _instance;
  static LocalizationService get instance => _instance ??= LocalizationService._internal();
  
  LocalizationService._internal();
  
  final ValueNotifier<Locale> _currentLocale = ValueNotifier(
    const Locale(_defaultLanguageCode)
  );
  
  /// Current locale notifier for listening to language changes
  ValueNotifier<Locale> get currentLocaleNotifier => _currentLocale;
  
  /// Current locale
  Locale get currentLocale => _currentLocale.value;
  
  /// Supported locales
  List<Locale> get supportedLocales => AppLocalizations.supportedLocales;
  
  /// Available languages with their display names
  Map<String, String> get availableLanguages => {
    'en': 'English',
    'es': 'Español',
  };
  
  /// Initialize the localization service
  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLanguageCode = prefs.getString(_languageCodeKey) ?? _defaultLanguageCode;
    
    // Validate that the saved language is supported
    if (supportedLocales.any((locale) => locale.languageCode == savedLanguageCode)) {
      _currentLocale.value = Locale(savedLanguageCode);
    } else {
      _currentLocale.value = const Locale(_defaultLanguageCode);
    }
  }
  
  /// Change the app language
  Future<void> changeLanguage(String languageCode) async {
    if (!supportedLocales.any((locale) => locale.languageCode == languageCode)) {
      throw ArgumentError('Unsupported language code: $languageCode');
    }
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageCodeKey, languageCode);
    
    _currentLocale.value = Locale(languageCode);
  }
  
  /// Get the display name for a language code
  String getLanguageDisplayName(String languageCode) {
    return availableLanguages[languageCode] ?? languageCode;
  }
  
  /// Check if RTL is needed for current language
  bool get isRTL {
    // Add RTL languages here when needed (Arabic, Hebrew, etc.)
    return false;
  }
  
  /// Get system locale if supported, otherwise return default
  Locale getSystemLocale() {
    final systemLocale = WidgetsBinding.instance.window.locale;
    final isSupported = supportedLocales.any(
      (locale) => locale.languageCode == systemLocale.languageCode
    );
    
    return isSupported ? systemLocale : const Locale(_defaultLanguageCode);
  }
  
  /// Set language to system default
  Future<void> useSystemLanguage() async {
    final systemLocale = getSystemLocale();
    await changeLanguage(systemLocale.languageCode);
  }
  
  /// Clear saved language preference (will use system default)
  Future<void> clearLanguagePreference() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_languageCodeKey);
    
    final systemLocale = getSystemLocale();
    _currentLocale.value = systemLocale;
  }
}

/// Widget that rebuilds when locale changes
class LocalizationBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, Locale locale) builder;
  
  const LocalizationBuilder({
    super.key,
    required this.builder,
  });
  
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: LocalizationService.instance.currentLocaleNotifier,
      builder: (context, locale, child) {
        return builder(context, locale);
      },
    );
  }
}

/// Extension to get localized strings easily
extension BuildContextLocalizations on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}

/// Utility class for common localization tasks
class LocalizationUtils {
  LocalizationUtils._();
  
  /// Format a date according to current locale
  static String formatDate(BuildContext context, DateTime date) {
    return context.l10n.formatDate(date);
  }
  
  /// Format a date and time according to current locale
  static String formatDateTime(BuildContext context, DateTime dateTime) {
    return context.l10n.formatDateTime(dateTime);
  }
  
  /// Get relative time string (e.g., "2 days ago", "in 3 days")
  static String getRelativeTime(BuildContext context, DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);
    final absoluteDays = difference.inDays.abs();
    
    if (difference.inDays == 0) {
      return context.l10n.today;
    } else if (difference.inDays == -1) {
      return context.l10n.yesterday;
    } else if (difference.inDays == 1) {
      return context.l10n.tomorrow;
    } else if (difference.inDays < 0) {
      return context.l10n.daysAgo(absoluteDays);
    } else {
      return context.l10n.daysFromNow(absoluteDays);
    }
  }
  
  /// Get warranty status with localized text
  static String getWarrantyStatus(BuildContext context, DateTime? warrantyExpiry) {
    if (warrantyExpiry == null) {
      return ''; // No warranty info
    }
    
    final now = DateTime.now();
    final difference = warrantyExpiry.difference(now);
    
    if (difference.inDays < 0) {
      // Warranty expired
      return context.l10n.warrantyExpiredSince(difference.inDays.abs());
    } else if (difference.inDays <= 30) {
      // Warranty expiring soon
      return context.l10n.warrantyExpiresIn(difference.inDays);
    } else {
      // Warranty valid
      return context.l10n.warrantyValid;
    }
  }
  
  /// Get asset type display name
  static String getAssetTypeDisplayName(BuildContext context, String assetType) {
    switch (assetType.toLowerCase()) {
      case 'laptop':
        return context.l10n.laptop;
      case 'desktop':
        return context.l10n.desktop;
      case 'monitor':
        return context.l10n.monitor;
      case 'keyboard':
        return context.l10n.keyboard;
      case 'mouse':
        return context.l10n.mouse;
      case 'printer':
        return context.l10n.printer;
      case 'camera':
        return context.l10n.camera;
      case 'phone':
        return context.l10n.phone;
      case 'tablet':
        return context.l10n.tablet;
      case 'server':
        return context.l10n.server;
      case 'network_equipment':
        return context.l10n.networkEquipment;
      default:
        return context.l10n.other;
    }
  }
  
  /// Get asset status display name
  static String getAssetStatusDisplayName(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return context.l10n.available;
      case 'assigned':
        return context.l10n.assigned;
      case 'maintenance':
        return context.l10n.maintenance;
      case 'retired':
        return context.l10n.retired;
      case 'lost':
        return context.l10n.lost;
      case 'damaged':
        return context.l10n.damaged;
      default:
        return status;
    }
  }
}
