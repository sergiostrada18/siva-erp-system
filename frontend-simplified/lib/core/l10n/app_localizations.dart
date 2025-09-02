import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationsDelegates` list, and the locales they support in the app's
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
/// Please make sure to update your pubspec.yaml file to include the following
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
/// To configure the locales supported by your app, you'll need to edit this
/// file.
///
/// First, open your project's ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project's Runner folder.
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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es')
  ];

  // Common
  String get appTitle;
  String get loading;
  String get error;
  String get success;
  String get cancel;
  String get confirm;
  String get save;
  String get delete;
  String get edit;
  String get search;
  String get filter;
  String get refresh;
  String get noData;
  String get retry;
  String get close;
  String get back;
  String get next;
  String get previous;
  String get yes;
  String get no;
  String get add;
  String get remove;
  String get select;
  String get clear;
  String get apply;
  String get reset;

  // Navigation
  String get dashboard;
  String get settings;
  String get profile;
  String get logout;
  String get home;

  // IT Management
  String get itManagement;
  String get assets;
  String get myAssets;
  String get allAssets;
  String get addAsset;
  String get editAsset;
  String get deleteAsset;
  String get assignAsset;
  String get unassignAsset;
  String get assetDetails;
  String get assetHistory;
  String get assetMaintenance;

  // Asset Fields
  String get assetTag;
  String get serialNumber;
  String get model;
  String get brand;
  String get assetType;
  String get status;
  String get location;
  String get assignedTo;
  String get purchaseDate;
  String get warrantyExpiry;
  String get cost;
  String get supplier;
  String get notes;
  String get specifications;

  // Asset Types
  String get laptop;
  String get desktop;
  String get monitor;
  String get keyboard;
  String get mouse;
  String get printer;
  String get camera;
  String get phone;
  String get tablet;
  String get server;
  String get networkEquipment;
  String get other;

  // Asset Status
  String get available;
  String get assigned;
  String get maintenance;
  String get retired;
  String get lost;
  String get damaged;

  // Validation Messages
  String get fieldRequired;
  String fieldMustBe(String field, String requirement);
  String get invalidEmail;
  String get invalidDate;
  String get invalidNumber;
  String get passwordTooShort;
  String get passwordsDoNotMatch;

  // Error Messages
  String get networkError;
  String get serverError;
  String get unauthorizedError;
  String get notFoundError;
  String get timeoutError;
  String get unknownError;
  String get validationError;

  // Success Messages
  String get assetCreated;
  String get assetUpdated;
  String get assetDeleted;
  String get assetAssigned;
  String get assetUnassigned;

  // Dialogs
  String get deleteConfirmation;
  String deleteAssetConfirmation(String assetTag);
  String get assignAssetTitle;
  String get selectEmployee;
  String assignAssetConfirmation(String assetTag, String employee);
  String unassignAssetConfirmation(String assetTag);

  // Date Formatting
  String formatDate(DateTime date);
  String formatDateTime(DateTime dateTime);
  String get today;
  String get yesterday;
  String get tomorrow;
  String daysAgo(int days);
  String daysFromNow(int days);

  // Warranty
  String get warrantyValid;
  String get warrantyExpired;
  String get warrantyExpiringSoon;
  String warrantyExpiresIn(int days);
  String warrantyExpiredSince(int days);

  // Search and Filter
  String get searchAssets;
  String get filterByType;
  String get filterByStatus;
  String get filterByLocation;
  String get filterByEmployee;
  String get clearFilters;
  String get sortBy;
  String get sortByDate;
  String get sortByName;
  String get sortByStatus;
  String get ascending;
  String get descending;

  // Pagination
  String get itemsPerPage;
  String get page;
  String get ofText;
  String showingResults(int start, int end, int total);

  // Export/Import
  String get exportData;
  String get importData;
  String get exportToCsv;
  String get exportToPdf;
  String get exportToExcel;
  String get selectFile;
  String get uploadFile;
  String get downloadTemplate;

  // Notifications
  String get notifications;
  String get markAsRead;
  String get markAllAsRead;
  String get noNotifications;
  String assetAssignedNotification(String assetTag);
  String assetUnassignedNotification(String assetTag);
  String warrantyExpiringNotification(String assetTag, int days);
  String maintenanceRequiredNotification(String assetTag);

  // Offline
  String get offlineMode;
  String get syncData;
  String get lastSync;
  String get syncFailed;
  String get syncInProgress;
  String get dataOutOfSync;
  String get workingOffline;

  // Permissions
  String get permissions;
  String get accessDenied;
  String get insufficientPermissions;
  String get requestPermission;
  String get viewAssets;
  String get createAssets;
  String get editAssets;
  String get deleteAssets;
  String get assignAssets;
  String get manageAssets;
  String get adminAccess;

  // Forms
  String get requiredField;
  String get optionalField;
  String get selectOption;
  String get enterValue;
  String get chooseDate;
  String get uploadImage;
  String get removeImage;
  String get addSpecification;
  String get removeSpecification;

  // Camera Specifications
  String get resolution;
  String get lensType;
  String get batteryLife;
  String get storageCapacity;
  String get connectivity;
  String get features;

  // Common Specifications
  String get processor;
  String get memory;
  String get storage;
  String get screenSize;
  String get operatingSystem;
  String get ports;
  String get wireless;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue on GitHub with a '
    'reproducible example of the issue and the full stacktrace.'
  );
}
