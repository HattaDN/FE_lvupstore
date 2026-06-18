import 'package:intl/intl.dart';

class CurrencyFormatter {
  static String format(dynamic amount) {
    final num value = num.tryParse(amount.toString()) ?? 0;
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(value);
  }
}
