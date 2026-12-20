import 'package:intl/intl.dart';

import '../l10n/tr.dart';

/// Display helpers, in the app's language. Times are shown in the device's zone.
abstract final class Fmt {
  static final _date = DateFormat('yyyy.MM.dd');
  static final _time = DateFormat('HH:mm');
  static const _weekdays = [
    'Даваа',
    'Мягмар',
    'Лхагва',
    'Пүрэв',
    'Баасан',
    'Бямба',
    'Ням',
  ];

  static String date(DateTime d) => _date.format(d.toLocal());
  static String time(DateTime d) => _time.format(d.toLocal());
  static String weekday(DateTime d) => tr(_weekdays[d.toLocal().weekday - 1]);

  static bool isToday(DateTime d, {DateTime? now}) {
    final a = d.toLocal();
    final b = (now ?? DateTime.now()).toLocal();
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// "Дөнгөж сая", "15 минутын өмнө", "2 цагийн өмнө", "Өчигдөр", else the date.
  static String ago(DateTime d, {DateTime? now}) {
    final n = now ?? DateTime.now();
    final diff = n.difference(d);
    if (diff.inMinutes < 1) return tr('Дөнгөж сая');
    if (diff.inHours < 1) return tr('{0} минутын өмнө', [diff.inMinutes]);
    if (diff.inHours < 24 && isToday(d, now: n)) {
      return tr('{0} цагийн өмнө', [diff.inHours]);
    }
    if (isToday(d.add(const Duration(days: 1)), now: n)) return tr('Өчигдөр');
    return date(d);
  }

  /// 3500000 → "3.5 сая ₮"; smaller amounts in full: "₮850,000".
  static String money(num amount) {
    if (amount >= 1000000) {
      final m = amount / 1000000;
      final text = m == m.roundToDouble()
          ? m.toStringAsFixed(0)
          : m.toStringAsFixed(1);
      return tr('{0} сая ₮', [text]);
    }
    return '₮${NumberFormat('#,###').format(amount)}';
  }
}
