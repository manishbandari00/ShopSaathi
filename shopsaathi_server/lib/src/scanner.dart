import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'dart:io';

final _localKey = Platform.environment['SHOP_LOCAL_WORKER'] ?? '';
bool get localScanner => _localKey.length == 44;
DateTime? _lastLocalPoll;

class Worker {
  final String key;
  final DateTime expiry = DateTime.now().add(const Duration(hours: 4));
  DateTime? ping, started;
  String? job, image, result;
  Map? prices;
  Worker(this.key);
}

final _workers = <String, Worker>{};
void prune() {
  final now = DateTime.now();
  _workers.removeWhere((_, w) => now.isAfter(w.expiry));
  for (final w in _workers.values) {
    if (w.started != null && now.difference(w.started!).inMinutes >= 5) {
      w.image = null;
      w.result = null;
      w.job = null;
      w.started = null;
      w.prices = null;
    }
  }
}

String error(String msg) => jsonEncode({'error': msg});
String pair(String owner, String key) {
  prune();
  if (_workers.length >= 16 && !_workers.containsKey(owner))
    return error('All scanner slots busy.');
  _workers[owner] = Worker(key);
  Timer(const Duration(hours: 4), () {
    if (_workers[owner]?.key == key) _workers.remove(owner);
  });
  return jsonEncode({'key': key});
}

String disconnect(String owner) {
  _workers.remove(owner);
  return '{}';
}

String enqueue(String owner, String image, Map prices) {
  prune();
  if (localScanner) {
    if (_workers.values.any((w) => w.image != null)) {
      return error('Scanner busy. Wait for the previous bill.');
    }
    if (_lastLocalPoll == null ||
        DateTime.now().difference(_lastLocalPoll!).inSeconds > 20) {
      return error(
        'Laptop scanner is starting or unavailable. Check the server terminal and retry.',
      );
    }
    _workers[owner] = Worker(_localKey)..ping = _lastLocalPoll;
  }
  final w = _workers[owner];
  if (w == null ||
      w.ping == null ||
      DateTime.now().difference(w.ping!).inSeconds > 20)
    return error('Scanner offline. Pair your laptop on Home first.');
  if (w.job != null && w.result == null)
    return error('Previous scan still processing.');
  w.job = Random.secure().nextInt(1 << 30).toString();
  w.started = DateTime.now();
  w.result = null;
  w.image = image;
  w.prices = prices;
  final id = w.job;
  Timer(const Duration(minutes: 5), () {
    if (w.job == id) {
      w.image = null;
      w.prices = null;
      w.result = null;
      w.job = null;
      w.started = null;
      if (localScanner && identical(_workers[owner], w)) _workers.remove(owner);
    }
  });
  return jsonEncode({'job': w.job});
}

String status(String owner, String job) {
  prune();
  final w = _workers[owner];
  if (w == null || w.job != job) return error('Scan expired. Please retry.');
  return w.result ?? '{}';
}

String exchange(String key, String reply) {
  prune();
  final local = localScanner && key == _localKey;
  if (local) _lastLocalPoll = DateTime.now();
  for (final w in _workers.values) {
    if (local && w.image == null) continue;
    if (key != w.key) continue;
    w.ping = DateTime.now();
    if (reply.isNotEmpty && reply.length <= 90000) {
      final r = jsonDecode(reply);
      if (w.job != null && r['job'] == w.job && w.result == null) {
        w.result = jsonEncode(r['result']);
        w.image = null;
        w.prices = null;
      }
    }
    if (w.image == null) return '{}';
    return jsonEncode({'job': w.job, 'photo': w.image, 'catalog': w.prices});
  }
  return local ? '{}' : error('Pair again');
}
