int? parseHundredths(String? value) {
  final raw = value?.trim().replaceAll(',', '.') ?? '';
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(raw)) return null;
  final parts = raw.split('.');
  return int.parse(parts.first) * 100 +
      (parts.length == 2 ? int.parse(parts.last.padRight(2, '0')) : 0);
}

bool isCalendarDate(String value) {
  if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return false;
  final date = DateTime.tryParse(value);
  return date != null && date.toIso8601String().startsWith(value);
}
