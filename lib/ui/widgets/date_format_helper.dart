const List<String> _months = [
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

/// Formats a date as `Dec 21, 2026`.
String formatShortDate(DateTime date) {
  final month = _months[date.month - 1];
  return '$month ${date.day}, ${date.year}';
}

/// Formats a date and time as `Dec 21, 2026, 4:00 PM`.
String formatDateAndTime(DateTime date) {
  final datePart = formatShortDate(date);
  final period = date.hour >= 12 ? 'PM' : 'AM';
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minutes = date.minute.toString().padLeft(2, '0');
  return '$datePart, $hour12:$minutes $period';
}
