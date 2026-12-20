import 'dart:convert';
import 'dart:math';
import 'package:serverpod/serverpod.dart';
import 'logic.dart';
import 'generated/protocol.dart';
import 'scanner.dart';

String owner(Session s) => s.authenticated!.userIdentifier;
String pack(ShopRecord r) => jsonEncode({
  'localScanner': localScanner,
  'revision': r.revision,
  'data': jsonDecode(r.payload),
});
Future<String> readShop(Session s) async {
  final id = owner(s);
  final r = await ShopRecord.db.findFirstRow(
    s,
    where: (t) => t.owner.equals(id),
  );
  if (r != null) return pack(r);
  final record = ShopRecord(
    owner: id,
    revision: 0,
    payload: jsonEncode(initial()),
  );
  return pack(await ShopRecord.db.insertRow(s, record));
}

// Separate, owner-scoped records keep image bytes out of shop list responses.
String photoKey(String user, String id) =>
    'bill-photo:${jsonEncode([user, id])}';

bool validPhoto(dynamic value) {
  if (value is! String ||
      value.length > 480000 ||
      !value.startsWith('data:image/jpeg;base64,'))
    return false;
  try {
    final bytes = base64Decode(value.substring(23));
    return bytes.length > 4 &&
        bytes[0] == 255 &&
        bytes[1] == 216 &&
        bytes[bytes.length - 2] == 255 &&
        bytes.last == 217;
  } on FormatException {
    return false;
  }
}

Future<String> writeShop(Session s, int revision, String request) async {
  if (request.length > 800000) throw FormatException();
  final body = jsonDecode(request) as Data;
  return s.db.transaction((tr) async {
    final record = (await ShopRecord.db.findFirstRow(
      s,
      where: (t) => t.owner.equals(owner(s)),
      transaction: tr,
      lockMode: LockMode.forUpdate,
    ))!;
    if (record.revision != revision) return jsonEncode({'conflict': true});
    final db = jsonDecode(record.payload) as Data;
    final kind = body['type'];
    final photo = body['photo'];
    final bills = db['bills'] as List;
    final id = kind == 'draft' ? body['bill']['id'] : body['id'];
    final existing = bills.where((b) => b['id'] == id).firstOrNull;
    if (kind == 'attach' && (existing == null || photo == null))
      return error('Choose a bill and photo.');
    if (photo != null) {
      if ((kind != 'draft' && kind != 'attach') ||
          id is! String ||
          id.length > 100 ||
          !validPhoto(photo))
        return error('Choose a valid bill photo.');
      if (existing?['hasPhoto'] == true)
        return error('Photo already attached.');
    }
    final problem = kind == 'attach' ? null : applyCommand(db, body);
    if (problem != null) return error(problem);
    if (photo != null) {
      final bill = bills.firstWhere((b) => b['id'] == id);
      bill['hasPhoto'] = true;
      await ShopRecord.db.insertRow(
        s,
        ShopRecord(owner: photoKey(owner(s), id), revision: 0, payload: photo),
        transaction: tr,
      );
    }
    if (kind == 'discard' &&
        existing?['saved'] == false &&
        existing?['hasPhoto'] == true) {
      await ShopRecord.db.deleteWhere(
        s,
        where: (t) => t.owner.equals(photoKey(owner(s), id)),
        transaction: tr,
      );
    }
    record.payload = jsonEncode(db);
    record.revision++;
    await ShopRecord.db.updateRow(s, record, transaction: tr);
    return pack(record);
  });
}

String? applyCommand(Data db, Data body) {
  final List bills = db['bills'];
  final Map ledger = db['ledger'];
  final name = (body['name'] ?? '').toString().trim();
  switch (body['type']) {
    case 'draft':
    case 'confirm':
      final b = body['bill'] as Data;
      if (b['id'] is! String ||
          b['in'] is! bool ||
          b['rows'] is! List ||
          b['rows'].length > 200)
        return 'Invalid bill';
      if (b['who'] != 'Walk-in' && !ledger.containsKey(b['who']))
        return 'Select a saved customer.';
      final idx = bills.indexWhere((v) => v['id'] == b['id']);
      if (idx >= 0 && bills[idx]['saved'] == true) return 'Already confirmed';
      if (b['hash'] != null &&
          bills.any((v) => v['hash'] == b['hash'] && v['id'] != b['id']))
        return 'Duplicate photo. Refresh and open the earlier bill.';
      final clean = <String, dynamic>{
        for (final key in [
          'id',
          'who',
          'paid',
          'rows',
          'in',
          'hash',
          'written',
        ])
          key: b[key],
        'saved': false,
        if (idx >= 0 && bills[idx]['hasPhoto'] == true) 'hasPhoto': true,
      };
      if (body['type'] == 'confirm') {
        for (final row in clean['rows']) {
          if (!RegExp(r'^\d+(\.\d{1,3})?$').hasMatch(row['qty'].toString()) ||
              !RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(row['price'].toString()))
            return 'Check quantities and prices.';
        }
        final error = confirm(db, clean);
        if (error != null) return error;
        clean['date'] = DateTime.now()
            .toUtc()
            .add(const Duration(hours: 5, minutes: 30))
            .toIso8601String();
      }
      if (idx < 0) {
        bills.insert(0, clean);
      } else {
        bills[idx] = clean;
      }
    case 'discard':
      bills.removeWhere((b) => b['id'] == body['id'] && b['saved'] != true);
    case 'customer':
      if (name.isEmpty || name.length > 80 || name.toLowerCase() == 'walk-in')
        return 'Check customer name';
      ledger.putIfAbsent(match(ledger, name) ?? name, () => 0);
    case 'repay':
      final amount = body['amount'];
      if (!ledger.containsKey(name) ||
          amount is! int ||
          amount <= 0 ||
          amount > ledger[name])
        return 'Check payment';
      ledger[name] -= amount;
      db['payments'].insert(0, {
        'who': name,
        'amount': amount,
        'date': DateTime.now().toUtc().toIso8601String(),
      });
    case 'approve':
      db['orders'] = [
        for (final e in (db['stock'] as Map).entries)
          if (e.value <= 5) '${e.key} × ${fmt(20 - e.value)}',
      ];
    case 'close':
      db['orders'] = [];
    default:
      return 'Invalid action';
  }
  return null;
}

Future<String> readImage(Session s, String data) async {
  final user = owner(s);
  if (data.startsWith('photo:')) {
    final key = photoKey(user, data.substring(6));
    final row = await ShopRecord.db.findFirstRow(
      s,
      where: (t) => t.owner.equals(key),
    );
    return jsonEncode({'photo': row?.payload});
  }
  if (localScanner && (data == 'pair' || data == 'disconnect'))
    return error('Local scanner connects automatically.');
  if (data == 'pair') {
    final key = base64Url.encode(
      List.generate(32, (_) => Random.secure().nextInt(256)),
    );
    return pair(user, key);
  }
  if (data.startsWith('status:')) return status(user, data.substring(7));
  if (data == 'disconnect') return disconnect(user);
  if (data.length > 4800000 || !data.startsWith('data:image/jpeg;base64,'))
    return jsonEncode({'error': 'Use a smaller photo.'});
  final shop = jsonDecode(await readShop(s))['data'];
  return enqueue(user, data, shop['prices']);
}
