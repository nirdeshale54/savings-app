/// "Rs 1,00,000": last three digits, then pairs.
String rupees(int amount) {
  final s = amount.toString();
  if (s.length <= 3) return 'Rs $s';
  final head = s.substring(0, s.length - 3);
  final grouped = head.replaceAllMapped(RegExp(r'\B(?=(\d{2})+$)'), (_) => ',');
  return 'Rs $grouped,${s.substring(s.length - 3)}';
}
