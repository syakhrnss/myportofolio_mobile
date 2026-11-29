/// Mengubah [date] menjadi teks yyyy-MM-dd (format yang diterima DRF).
String toApiDate(DateTime date) {
  final mm = date.month.toString().padLeft(2, '0');
  final dd = date.day.toString().padLeft(2, '0');
  return '${date.year}-$mm-$dd';
}

/// Mengubah teks yyyy-MM-dd dari API menjadi dd/mm/yyyy.
/// Jika formatnya tidak dikenali, teks aslinya di-return.
String formatApiDate(String value) {
  final date = DateTime.tryParse(value);
  if (date == null) return value;
  final dd = date.day.toString().padLeft(2, '0');
  final mm = date.month.toString().padLeft(2, '0');
  return '$dd/$mm/${date.year}';
}

/// Rentang tanggal, misalnya "01/06/2025 - 31/08/2025" atau
/// "01/06/2025 - Sekarang" jika [end] null.
String formatDateRange(String start, String? end) {
  final endText = end == null ? 'Sekarang' : formatApiDate(end);
  return '${formatApiDate(start)} - $endText';
}
