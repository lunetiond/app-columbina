class AgendaEntry {
  const AgendaEntry({required this.dateKey, required this.text});

  final String dateKey;
  final String text;

  static const int maxLength = 40;

  static String keyFor(DateTime date) => '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  static DateTime dateFromKey(String key) => DateTime.parse(key);

  static String normalize(String raw) {
    final trimmed = raw.trim();
    return trimmed.length > maxLength
        ? trimmed.substring(0, maxLength)
        : trimmed;
  }

  bool get isEmpty => text.trim().isEmpty;
}