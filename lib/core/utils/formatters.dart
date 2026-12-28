import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  static final NumberFormat _idNum = NumberFormat('#,##0', 'id_ID');

  static String rupiah(num value, {bool withPrefix = true, bool signed = false}) {
    final absVal = value.abs().round();
    final formatted = _idNum.format(absVal).replaceAll(',', '.');
    final prefix = withPrefix ? 'Rp ' : '';
    if (signed) {
      if (value > 0) return '+$prefix$formatted';
      if (value < 0) return '-$prefix$formatted';
    }
    return value < 0 ? '-$prefix$formatted' : '$prefix$formatted';
  }

  static String compactRupiah(num value) {
    final absVal = value.abs();
    if (absVal >= 1000000) {
      final jt = (absVal / 1000000).toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '').replaceAll('.', ',');
      return 'Rp ${jt}jt';
    }
    if (absVal >= 1000) {
      final rb = (absVal / 1000).round();
      return 'Rp ${rb}rb';
    }
    return rupiah(value);
  }

  static String percent(double value) {
    return '${value.toStringAsFixed(1).replaceAll('.', ',')}%';
  }

  static String dateShort(DateTime dt) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]}';
  }

  static String dateOnly(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}';
  }

  static String weekdayShort(DateTime dt) {
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    return days[dt.weekday - 1];
  }

  static String ddMm(DateTime dt) {
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';
  }

  static String timeWib(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }

  static String monthYear(DateTime dt) {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  static String dateTimeFull(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day.toString().padLeft(2, '0')} ${months[dt.month - 1]} ${dt.year}, $hh:$mm';
  }

  /// Safely extracts 1-2 uppercase initials from a display name.
  static String initials(String name, {int maxChars = 2}) {
    final clean = name.trim();
    if (clean.isEmpty) return 'WK';
    final parts = clean.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2 && maxChars >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    final take = clean.length >= maxChars ? maxChars : clean.length;
    return clean.substring(0, take).toUpperCase();
  }
}
