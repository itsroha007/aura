String dayId(DateTime d) => '${d.year}-${d.month}-${d.day}';

DateTime dayShift(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

DateTime? parseDayId(String id) {
  final p = id.split('-');
  if (p.length != 3) return null;
  final y = int.tryParse(p[0]);
  final m = int.tryParse(p[1]);
  final d = int.tryParse(p[2]);
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}