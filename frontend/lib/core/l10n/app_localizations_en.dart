import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'ERP System';

  @override
  String get loading => 'Loading...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Confirm';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get search => 'Search';

  @override
  String get filter => 'Filter';

  @override
  String get refresh => 'Refresh';

  @override
  String get noData => 'No data available';

  @override
  String get retry => 'Retry';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get add => 'Add';

  @override
  String get remove => 'Remove';

  @override
  String get select => 'Select';

  @override
  String get clear => 'Clear';

  @override
  String get apply => 'Apply';

  @override
  String get reset => 'Reset';

  // Navigation
  @override
  String get dashboard => 'Dashboard';

  @override
  String get settings => 'Settings';

  @override
  String get profile => 'Profile';

  @override
  String get logout => 'Logout';

  @override
  String get home => 'Home';

  // IT Management
  @override
  String get itManagement => 'IT Management';

  @override
  String get assets => 'Assets';

  @override
  String get myAssets => 'My Assets';

  @override
  String get allAssets => 'All Assets';

  @override
  String get addAsset => 'Add Asset';

  @override
  String get editAsset => 'Edit Asset';

  @override
  String get deleteAsset => 'Delete Asset';

  @override
  String get assignAsset => 'Assign Asset';

  @override
  String get unassignAsset => 'Unassign Asset';

  @override
  String get assetDetails => 'Asset Details';

  @override
  String get assetHistory => 'Asset History';

  @override
  String get assetMaintenance => 'Asset Maintenance';

  // Asset Fields
  @override
  String get assetTag => 'Asset Tag';

  @override
  String get serialNumber => 'Serial Number';

  @override
  String get model => 'Model';

  @override
  String get brand => 'Brand';

  @override
  String get assetType => 'Asset Type';

  @override
  String get status => 'Status';

  @override
  String get location => 'Location';

  @override
  String get assignedTo => 'Assigned To';

  @override
  String get purchaseDate => 'Purchase Date';

  @override
  String get warrantyExpiry => 'Warranty Expiry';

  @override
  String get cost => 'Cost';

  @override
  String get supplier => 'Supplier';

  @override
  String get notes => 'Notes';

  @override
  String get specifications => 'Specifications';

  // Asset Types
  @override
  String get laptop => 'Laptop';

  @override
  String get desktop => 'Desktop';

  @override
  String get monitor => 'Monitor';

  @override
  String get keyboard => 'Keyboard';

  @override
  String get mouse => 'Mouse';

  @override
  String get printer => 'Printer';

  @override
  String get camera => 'Camera';

  @override
  String get phone => 'Phone';

  @override
  String get tablet => 'Tablet';

  @override
  String get server => 'Server';

  @override
  String get networkEquipment => 'Network Equipment';

  @override
  String get other => 'Other';

  // Asset Status
  @override
  String get available => 'Available';

  @override
  String get assigned => 'Assigned';

  @override
  String get maintenance => 'Maintenance';

  @override
  String get retired => 'Retired';

  @override
  String get lost => 'Lost';

  @override
  String get damaged => 'Damaged';

  // Validation Messages
  @override
  String get fieldRequired => 'This field is required';

  @override
  String fieldMustBe(String field, String requirement) {
    return '$field must be $requirement';
  }

  @override
  String get invalidEmail => 'Please enter a valid email address';

  @override
  String get invalidDate => 'Please enter a valid date';

  @override
  String get invalidNumber => 'Please enter a valid number';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  // Error Messages
  @override
  String get networkError => 'Network connection error';

  @override
  String get serverError => 'Server error occurred';

  @override
  String get unauthorizedError => 'Unauthorized access';

  @override
  String get notFoundError => 'Resource not found';

  @override
  String get timeoutError => 'Request timeout';

  @override
  String get unknownError => 'Unknown error occurred';

  @override
  String get validationError => 'Validation error';

  // Success Messages
  @override
  String get assetCreated => 'Asset created successfully';

  @override
  String get assetUpdated => 'Asset updated successfully';

  @override
  String get assetDeleted => 'Asset deleted successfully';

  @override
  String get assetAssigned => 'Asset assigned successfully';

  @override
  String get assetUnassigned => 'Asset unassigned successfully';

  // Dialogs
  @override
  String get deleteConfirmation => 'Are you sure you want to delete this item?';

  @override
  String deleteAssetConfirmation(String assetTag) {
    return 'Are you sure you want to delete asset $assetTag?';
  }

  @override
  String get assignAssetTitle => 'Assign Asset';

  @override
  String get selectEmployee => 'Select Employee';

  @override
  String assignAssetConfirmation(String assetTag, String employee) {
    return 'Assign asset $assetTag to $employee?';
  }

  @override
  String unassignAssetConfirmation(String assetTag) {
    return 'Unassign asset $assetTag?';
  }

  // Date Formatting
  @override
  String formatDate(DateTime date) {
    return intl.DateFormat.yMd('en').format(date);
  }

  @override
  String formatDateTime(DateTime dateTime) {
    return intl.DateFormat.yMd('en').add_jm().format(dateTime);
  }

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String daysFromNow(int days) {
    return 'in $days days';
  }

  // Warranty
  @override
  String get warrantyValid => 'Warranty Valid';

  @override
  String get warrantyExpired => 'Warranty Expired';

  @override
  String get warrantyExpiringSoon => 'Warranty Expiring Soon';

  @override
  String warrantyExpiresIn(int days) {
    return 'Warranty expires in $days days';
  }

  @override
  String warrantyExpiredSince(int days) {
    return 'Warranty expired $days days ago';
  }

  // Search and Filter
  @override
  String get searchAssets => 'Search assets...';

  @override
  String get filterByType => 'Filter by Type';

  @override
  String get filterByStatus => 'Filter by Status';

  @override
  String get filterByLocation => 'Filter by Location';

  @override
  String get filterByEmployee => 'Filter by Employee';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortByDate => 'Sort by Date';

  @override
  String get sortByName => 'Sort by Name';

  @override
  String get sortByStatus => 'Sort by Status';

  @override
  String get ascending => 'Ascending';

  @override
  String get descending => 'Descending';

  // Pagination
  @override
  String get itemsPerPage => 'Items per page';

  @override
  String get page => 'Page';

  @override
  String get ofText => 'of';

  @override
  String showingResults(int start, int end, int total) {
    return 'Showing $start-$end of $total results';
  }

  // Export/Import
  @override
  String get exportData => 'Export Data';

  @override
  String get importData => 'Import Data';

  @override
  String get exportToCsv => 'Export to CSV';

  @override
  String get exportToPdf => 'Export to PDF';

  @override
  String get exportToExcel => 'Export to Excel';

  @override
  String get selectFile => 'Select File';

  @override
  String get uploadFile => 'Upload File';

  @override
  String get downloadTemplate => 'Download Template';

  // Notifications
  @override
  String get notifications => 'Notifications';

  @override
  String get markAsRead => 'Mark as Read';

  @override
  String get markAllAsRead => 'Mark All as Read';

  @override
  String get noNotifications => 'No notifications';

  @override
  String assetAssignedNotification(String assetTag) {
    return 'Asset $assetTag has been assigned to you';
  }

  @override
  String assetUnassignedNotification(String assetTag) {
    return 'Asset $assetTag has been unassigned from you';
  }

  @override
  String warrantyExpiringNotification(String assetTag, int days) {
    return 'Asset $assetTag warranty expires in $days days';
  }

  @override
  String maintenanceRequiredNotification(String assetTag) {
    return 'Asset $assetTag requires maintenance';
  }

  // Offline
  @override
  String get offlineMode => 'Offline Mode';

  @override
  String get syncData => 'Sync Data';

  @override
  String get lastSync => 'Last Sync';

  @override
  String get syncFailed => 'Sync Failed';

  @override
  String get syncInProgress => 'Syncing...';

  @override
  String get dataOutOfSync => 'Data out of sync';

  @override
  String get workingOffline => 'Working offline';

  // Permissions
  @override
  String get permissions => 'Permissions';

  @override
  String get accessDenied => 'Access Denied';

  @override
  String get insufficientPermissions => 'Insufficient Permissions';

  @override
  String get requestPermission => 'Request Permission';

  @override
  String get viewAssets => 'View Assets';

  @override
  String get createAssets => 'Create Assets';

  @override
  String get editAssets => 'Edit Assets';

  @override
  String get deleteAssets => 'Delete Assets';

  @override
  String get assignAssets => 'Assign Assets';

  @override
  String get manageAssets => 'Manage Assets';

  @override
  String get adminAccess => 'Admin Access';

  // Forms
  @override
  String get requiredField => 'Required field';

  @override
  String get optionalField => 'Optional field';

  @override
  String get selectOption => 'Select an option';

  @override
  String get enterValue => 'Enter value';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get uploadImage => 'Upload Image';

  @override
  String get removeImage => 'Remove Image';

  @override
  String get addSpecification => 'Add Specification';

  @override
  String get removeSpecification => 'Remove Specification';

  // Camera Specifications
  @override
  String get resolution => 'Resolution';

  @override
  String get lensType => 'Lens Type';

  @override
  String get batteryLife => 'Battery Life';

  @override
  String get storageCapacity => 'Storage Capacity';

  @override
  String get connectivity => 'Connectivity';

  @override
  String get features => 'Features';

  // Common Specifications
  @override
  String get processor => 'Processor';

  @override
  String get memory => 'Memory';

  @override
  String get storage => 'Storage';

  @override
  String get screenSize => 'Screen Size';

  @override
  String get operatingSystem => 'Operating System';

  @override
  String get ports => 'Ports';

  @override
  String get wireless => 'Wireless';
}
