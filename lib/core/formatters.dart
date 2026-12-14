/// Utilitas pemformatan angka dan mata uang Rupiah tanpa ketergantungan paket eksternal.
class AppFormatters {
  AppFormatters._();

  /// Memformat bilangan bulat menjadi Rupiah Indonesia, misal: 18500 -> "Rp 18.500"
  static String rupiah(int value) {
    final isNegative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final reverseIndex = digits.length - i;
      buffer.write(digits[i]);
      if (reverseIndex > 1 && reverseIndex % 3 == 1) {
        buffer.write('.');
      }
    }
    return '${isNegative ? '-' : ''}Rp ${buffer.toString()}';
  }

  /// Memformat bilangan bulat dengan pemisah ribuan, misal: 1713 -> "1.713"
  static String number(int value) {
    return rupiah(value).replaceFirst('Rp ', '');
  }

  /// Memformat persentase rapi (tanpa .0 jika bulat).
  static String percentage(double value) {
    if ((value - value.roundToDouble()).abs() < 0.05) {
      return '${value.round()}%';
    }
    return '${value.toStringAsFixed(1)}%';
  }

  /// Memformat waktu singkat HH:mm:ss untuk log Math Inspector.
  static String timeShort(DateTime dt) {
    final h = dt.hour.toString().padLeft(2, '0');
    final m = dt.minute.toString().padLeft(2, '0');
    final s = dt.second.toString().padLeft(2, '0');
    return '$h:$m:$s';
  }
}
