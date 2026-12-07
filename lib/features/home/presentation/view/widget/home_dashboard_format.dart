import 'package:intl/intl.dart';

/// Formatting helpers shared by the home dashboard widgets.
///
/// Keeping the month names and number formats in one place avoids subtle
/// differences between the hero, KPI cards and insight card.
class HomeDashboardFormat {
  HomeDashboardFormat._();

  static const List<String> _monthsEnShort = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const List<String> _monthsArShort = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _monthsEnLong = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _monthsArLong = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static String moneyFull(double value, {required bool isArabic}) {
    return NumberFormat('#,##0', isArabic ? 'ar' : 'en').format(value);
  }

  static String moneyCompact(double value, {required bool isArabic}) {
    return NumberFormat.compact(locale: isArabic ? 'ar' : 'en').format(value);
  }

  static String percent(double value, {int decimals = 1}) {
    return '${value.toStringAsFixed(decimals)}%';
  }

  static String signedPercent(
    double value, {
    int decimals = 1,
    String suffix = '%',
  }) {
    final sign = value >= 0 ? '+' : '';
    return '$sign${value.toStringAsFixed(decimals)}$suffix';
  }

  static String monthShort(int monthNumber, {required bool isArabic}) {
    final index = monthNumber.clamp(1, 12) - 1;
    return isArabic ? _monthsArShort[index] : _monthsEnShort[index];
  }

  static String monthLong(int monthNumber, {required bool isArabic}) {
    final index = monthNumber.clamp(1, 12) - 1;
    return isArabic ? _monthsArLong[index] : _monthsEnLong[index];
  }

  static String currency({required bool isArabic}) => isArabic ? 'ر.س' : 'SAR';
}
