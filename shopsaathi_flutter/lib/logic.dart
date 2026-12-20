typedef Data = Map<String, dynamic>;
double number(dynamic x) =>
    double.tryParse('$x'.replaceAll(RegExp(r'[₹, ]'), '')) ?? 0;
String fmt(num n) => n.toStringAsFixed(2).replaceFirst(RegExp(r'\.00$'), '');
int cents(dynamic x) => (number(x) * 100).round();
String money(num n) => '₹${fmt(n / 100)}';
Data blank() => {'name': '', 'qty': '', 'price': ''};
List<Data> detected(Map result) {
  final rows = <Data>[];
  for (final r in result['items'] ?? []) {
    if (r is! Map) continue;
    final name = (r['name'] ?? '').toString().trim();
    if (name.isEmpty ||
        RegExp(
          r'^(grand total|total|subtotal|tax|gst)$',
          caseSensitive: false,
        ).hasMatch(name))
      continue;
    final q = number(r['qty']), p = number(r['price']), a = number(r['amount']);
    rows.add({
      'name': name,
      'qty': q > 0 ? fmt(q) : '',
      'price': p > 0
          ? fmt(p)
          : q > 0 && a > 0
          ? fmt(a / q)
          : '',
    });
  }
  return rows;
}

int subtotal(Map row) => (number(row['qty']) * cents(row['price'])).round();
int sum(List rows) => rows.fold<int>(0, (v, r) => v + subtotal(r));
Data initial() => {
  'stock': {'Maggi': 7, 'Oreo': 28, 'Sugar': 12, 'Soap': 10},
  'prices': <String, num>{'Maggi': 15, 'Oreo': 30, 'Sugar': 50, 'Soap': 40},
  'ledger': {'Ramesh': 0},
  'bills': [],
  'orders': [],
  'payments': [],
};
String? match(Map map, String name) {
  for (final k in map.keys) {
    if (k.toString().toLowerCase() == name.toLowerCase().trim()) return k;
  }
  return null;
}

String? confirm(Data db, Map bill) {
  final rows = bill['rows'] as List;
  final incoming = bill['in'] == true;
  final total = sum(rows);
  final who = bill['who'];
  final paid = incoming || who == 'Walk-in' || bill['paid'] == ''
      ? total
      : cents(bill['paid']);
  if (bill['saved'] == true) return 'Already saved';
  if (rows.isEmpty || total <= 0) return 'Enter at least one item';
  if (!incoming &&
      who != 'Walk-in' &&
      bill['paid'] != '' &&
      !RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(bill['paid']))
    return 'Check payment';
  if (paid < 0 || paid > total) return 'Check payment';
  final next = Map<String, dynamic>.from(db['stock']);
  for (final r in rows) {
    final name = r['name'].trim() as String;
    final q = number(r['qty']);
    if (name.isEmpty || q <= 0 || cents(r['price']) <= 0)
      return 'Check product, quantity and price';
    final key = match(next, name) ?? name;
    if (!incoming && (!next.containsKey(key) || next[key] < q))
      return 'Check stock for $name. Receive missing stock first.';
    next[key] = ((next[key] ?? 0) + (incoming ? q : -q)).toDouble();
  }
  db['stock'] = next;
  if (!incoming) {
    for (final r in rows) {
      db['prices'][match(next, r['name'])!] = number(r['price']);
    }
    if (who != 'Walk-in') db['ledger'][who] += total - paid;
  }
  bill.addAll(<String, dynamic>{
    'total': total,
    'received': paid,
    'saved': true,
    'date': DateTime.now().toIso8601String(),
  });
  return null;
}
