import 'package:intl/intl.dart';

/// Utility extensions for common operations
extension StringExtensions on String {
  /// Check if string is a valid email
  bool get isValidEmail {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  /// Capitalize first letter
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Title case
  String get titleCase {
    return split(' ').map((word) => word.capitalize).join(' ');
  }

  /// Check if string is numeric
  bool get isNumeric {
    return double.tryParse(this) != null;
  }

  /// Remove all whitespace
  String get removeWhitespace {
    return replaceAll(RegExp(r'\s+'), '');
  }

  /// Truncate string with ellipsis
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

extension DateTimeExtensions on DateTime {
  /// Format date to string
  String format([String pattern = 'yyyy-MM-dd']) {
    return DateFormat(pattern).format(this);
  }

  /// Format time to string
  String formatTime([String pattern = 'HH:mm']) {
    return DateFormat(pattern).format(this);
  }

  /// Format date and time
  String formatDateTime([String pattern = 'yyyy-MM-dd HH:mm']) {
    return DateFormat(pattern).format(this);
  }

  /// Check if date is today
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// Check if date is yesterday
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year && 
           month == yesterday.month && 
           day == yesterday.day;
  }

  /// Check if date is this week
  bool get isThisWeek {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    return isAfter(startOfWeek.subtract(const Duration(days: 1))) && 
           isBefore(endOfWeek.add(const Duration(days: 1)));
  }

  /// Get age from date
  int get age {
    final now = DateTime.now();
    int age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }

  /// Get relative time string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(this);

    if (difference.inDays > 365) {
      return 'Hace ${(difference.inDays / 365).floor()} año${(difference.inDays / 365).floor() == 1 ? '' : 's'}';
    } else if (difference.inDays > 30) {
      return 'Hace ${(difference.inDays / 30).floor()} mes${(difference.inDays / 30).floor() == 1 ? '' : 'es'}';
    } else if (difference.inDays > 0) {
      return 'Hace ${difference.inDays} día${difference.inDays == 1 ? '' : 's'}';
    } else if (difference.inHours > 0) {
      return 'Hace ${difference.inHours} hora${difference.inHours == 1 ? '' : 's'}';
    } else if (difference.inMinutes > 0) {
      return 'Hace ${difference.inMinutes} minuto${difference.inMinutes == 1 ? '' : 's'}';
    } else {
      return 'Hace un momento';
    }
  }
}

extension DoubleExtensions on double {
  /// Format as currency
  String toCurrency([String symbol = '\$']) {
    return '$symbol${toStringAsFixed(2)}';
  }

  /// Format with thousand separators
  String toFormattedString([int decimals = 2]) {
    return NumberFormat('#,##0.${'0' * decimals}').format(this);
  }

  /// Convert bytes to human readable format
  String toBytesString() {
    const suffixes = ['B', 'KB', 'MB', 'GB', 'TB'];
    int suffixIndex = 0;
    double size = this;

    while (size >= 1024 && suffixIndex < suffixes.length - 1) {
      size /= 1024;
      suffixIndex++;
    }

    return '${size.toStringAsFixed(2)} ${suffixes[suffixIndex]}';
  }
}

extension ListExtensions<T> on List<T> {
  /// Get unique elements
  List<T> get unique {
    return toSet().toList();
  }

  /// Check if list is null or empty
  bool get isNullOrEmpty {
    return isEmpty;
  }

  /// Get first element or null
  T? get firstOrNull {
    return isEmpty ? null : first;
  }

  /// Get last element or null
  T? get lastOrNull {
    return isEmpty ? null : last;
  }

  /// Chunk list into smaller lists
  List<List<T>> chunk(int size) {
    final chunks = <List<T>>[];
    for (int i = 0; i < length; i += size) {
      chunks.add(sublist(i, i + size > length ? length : i + size));
    }
    return chunks;
  }
}

extension MapExtensions<K, V> on Map<K, V> {
  /// Get value or default
  V getOrDefault(K key, V defaultValue) {
    return this[key] ?? defaultValue;
  }

  /// Check if map is null or empty
  bool get isNullOrEmpty {
    return isEmpty;
  }
}