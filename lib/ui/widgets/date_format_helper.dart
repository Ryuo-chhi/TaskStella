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

const List<String> _fullMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

/// Formats a date as `Dec 21, 2026`.
String formatShortDate(DateTime date) {
  final month = _months[date.month - 1];
  return '$month ${date.day}, ${date.year}';
}

/// Formats a date as `December 2026`.
String formatMonthYear(DateTime date) {
  final month = _fullMonths[date.month - 1];
  return '$month ${date.year}';
}

/// Formats a time as `4:00 PM`.
String formatTimeOnly(DateTime date) {
  final period = date.hour >= 12 ? 'PM' : 'AM';
  final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
  final minutes = date.minute.toString().padLeft(2, '0');
  return '$hour12:$minutes $period';
}

/// Formats a date and time as `Dec 21, 2026, 4:00 PM`.
String formatDateAndTime(DateTime date) {
  final datePart = formatShortDate(date);
  return '$datePart, ${formatTimeOnly(date)}';
}

/// Formats a task due date relative to [now] (`Today, 4:00 PM`, `Overdue by 1 day`, etc.).
String formatRelativeTaskDue(
  DateTime dueDate, {
  DateTime? now,
  bool isCompleted = false,
}) {
  final reference = now ?? DateTime.now();
  final refDay = DateTime(reference.year, reference.month, reference.day);
  final dueDay = DateTime(dueDate.year, dueDate.month, dueDate.day);

  if (!isCompleted && dueDate.isBefore(reference)) {
    final days = refDay.difference(dueDay).inDays;
    if (days <= 0) {
      return 'Overdue today';
    }
    if (days == 1) {
      return 'Overdue by 1 day';
    }
    return 'Overdue by $days days';
  }

  if (dueDay == refDay) {
    return 'Today, ${formatTimeOnly(dueDate)}';
  }
  if (dueDay == refDay.add(const Duration(days: 1))) {
    return 'Tomorrow, ${formatTimeOnly(dueDate)}';
  }
  return formatDateAndTime(dueDate);
}

/// Formats a completion timestamp as `Done today` or `Done Dec 21, 2026`.
String formatCompletedDate(DateTime completedAt, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final refDay = DateTime(reference.year, reference.month, reference.day);
  final doneDay = DateTime(
    completedAt.year,
    completedAt.month,
    completedAt.day,
  );
  if (doneDay == refDay) {
    return 'Done today';
  }
  return 'Done ${formatShortDate(completedAt)}';
}
