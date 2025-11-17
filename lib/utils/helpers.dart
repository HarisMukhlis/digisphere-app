// lib/utils/helpers.dart
import 'package:intl/intl.dart';

String formatIDR(double number) {
  final formatCurrency = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0, // Tidak menampilkan desimal untuk Rupiah
  );
  return formatCurrency.format(number);
}

// Kamu bisa tambahkan fungsi helper lain di sini jika perlu