class Fmt {
  Fmt._();

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  static String money(double value) => 'SLE ${value.toStringAsFixed(2)}';

  static String km(double value) =>
      '${value % 1 == 0 ? value.toStringAsFixed(0) : value.toStringAsFixed(1)} km';

  static String date(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

  static String dateTime(DateTime d) => '${date(d)}, ${time(d)}';

  /// 076123456 → 076 123 456
  static String phone(String p) {
    if (p.length != 9) return p;
    return '${p.substring(0, 3)} ${p.substring(3, 6)} ${p.substring(6)}';
  }
}
