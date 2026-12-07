String thousands(int value) {
  return value.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => '.',
      );
}

String rupiah(int value) => 'Rp ${thousands(value)}';

String compactNumber(num value) {
  final absolute = value.abs();
  if (absolute >= 1000000) {
    var text = (value / 1000000).toStringAsFixed(1).replaceAll('.', ',');
    if (text.endsWith(',0')) text = text.substring(0, text.length - 2);
    return '$text jt';
  }
  if (absolute >= 1000) return '${(value / 1000).round()} rb';
  return value.round().toString();
}

String rupiahCompact(num value) => 'Rp ${compactNumber(value)}';