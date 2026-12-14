/// Formats integer IDR amounts into dotted Rupiah strings (e.g. `Rp 2.150.000`).
String formatRupiah(int amount) {
  final digits = amount.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }

  final prefix = amount < 0 ? '-Rp ' : 'Rp ';
  return '$prefix$buffer';
}
