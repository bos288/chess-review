/// Small display helpers (no intl dependency needed yet).
library;

import '../chesscom/models.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// "12 Dec 2026", in local time.
String formatDate(DateTime t) {
  final l = t.toLocal();
  return '${l.day} ${_months[l.month - 1]} ${l.year}';
}

/// chess.com time controls: "180" → "3 min", "180+2" → "3+2",
/// "1/86400" → "1 day", "600+5" → "10+5", "30" → "30 s".
String formatTimeControl(String tc) {
  if (tc.contains('/')) {
    final seconds = int.tryParse(tc.split('/').last) ?? 0;
    final days = seconds ~/ 86400;
    return days == 1 ? '1 day' : '$days days';
  }
  final parts = tc.split('+');
  final base = int.tryParse(parts.first);
  if (base == null) return tc;
  final baseText = base % 60 == 0 ? '${base ~/ 60}' : '$base s';
  if (parts.length > 1) return '$baseText+${parts[1]}';
  return base % 60 == 0 ? '$baseText min' : baseText;
}

String timeClassName(TimeClass c) => switch (c) {
      TimeClass.bullet => 'Bullet',
      TimeClass.blitz => 'Blitz',
      TimeClass.rapid => 'Rapid',
      TimeClass.daily => 'Daily',
      TimeClass.other => 'Other',
    };
