import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart' as intl;

/// "Just now", "5 min ago", "2 h ago", "Yesterday", "Mon", "Nov 3".
/// Numbers use the digits of the current language (Bangla digits in Bangla).
String formatNoticeTime(
  BuildContext context,
  DateTime published,
  DateTime now,
) {
  final locale = context.locale.toString();
  String number(int n) => intl.NumberFormat.decimalPattern(locale).format(n);

  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(published.year, published.month, published.day);
  final dayDiff = today.difference(day).inDays;
  final age = now.difference(published);

  if (dayDiff <= 0) {
    if (age.inMinutes < 1) return context.tr('time.justNow');
    if (age.inHours < 1) {
      return context.tr('time.minutesAgo', args: [number(age.inMinutes)]);
    }
    return context.tr('time.hoursAgo', args: [number(age.inHours)]);
  }
  if (dayDiff == 1) return context.tr('time.yesterday');
  if (dayDiff < 7) return intl.DateFormat.E(locale).format(published);
  return intl.DateFormat.MMMd(locale).format(published);
}

String formatCount(BuildContext context, int value) =>
    intl.NumberFormat.decimalPattern(context.locale.toString()).format(value);
