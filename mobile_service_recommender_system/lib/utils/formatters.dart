import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _ngn = NumberFormat.currency(
    locale: 'en_NG',
    symbol: '₦',
    decimalDigits: 0,
  );

  static String currency(num amount) => _ngn.format(amount);

  static String date(DateTime date) => DateFormat('dd MMM yyyy').format(date);

  static String time(DateTime date) => DateFormat('hh:mm a').format(date);

  static String dateTime(DateTime date) =>
      DateFormat('dd MMM yyyy · hh:mm a').format(date);

  static String distanceKm(double km) {
    if (km < 1) return '${(km * 1000).round()} m';
    return '${km.toStringAsFixed(km < 10 ? 1 : 0)} km';
  }

  static String rating(double value) => value.toStringAsFixed(1);
}
