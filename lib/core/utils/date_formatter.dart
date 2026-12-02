class DateFormatter {
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static String _two(int value) => value.toString().padLeft(2, '0');

  static String time(DateTime date) => '${_two(date.hour)}:${_two(date.minute)}';

  static String date(DateTime date) =>
      '${date.day} ${_months[date.month - 1]} ${date.year}';

  static String dateTime(DateTime value) => '${date(value)}, ${time(value)}';

  static String compactStamp(DateTime date) =>
      '${date.year}${_two(date.month)}${_two(date.day)}';

  static bool isToday(DateTime value) {
    final now = DateTime.now();
    return value.year == now.year &&
        value.month == now.month &&
        value.day == now.day;
  }
}