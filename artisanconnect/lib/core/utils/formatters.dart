import 'package:intl/intl.dart';

/// Formats an FCFA amount with space-separated thousands and "FCFA" suffix.
/// Example: formatFCFA(2000) → "2 000 FCFA"
String formatFCFA(int amount) {
  if (amount == 0) return '0 FCFA';

  final formatted = NumberFormat('#,###', 'fr_FR').format(amount.abs());
  final sign = amount < 0 ? '-' : '';
  return '$sign$formatted FCFA';
}

/// Formats a date in French locale style.
/// Example: formatDate(DateTime(2026, 5, 19)) → "19 mai 2026"
String formatDate(DateTime date) {
  return DateFormat('d MMMM yyyy', 'fr_FR').format(date);
}

/// Formats a relative time in French.
/// Examples: "Il y a 5 min", "Il y a 2h", "Hier"
String formatRelativeTime(DateTime date) {
  final now = DateTime.now();
  final diff = now.difference(date);

  if (diff.inSeconds < 60) {
    return "À l'instant";
  } else if (diff.inMinutes < 60) {
    return 'Il y a ${diff.inMinutes} min';
  } else if (diff.inHours < 24) {
    return 'Il y a ${diff.inHours}h';
  } else if (diff.inDays == 1) {
    return 'Hier';
  } else if (diff.inDays < 7) {
    return 'Il y a ${diff.inDays} jours';
  } else {
    return formatDate(date);
  }
}
