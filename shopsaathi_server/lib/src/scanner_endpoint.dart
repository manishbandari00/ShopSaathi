import 'package:serverpod/serverpod.dart';
import 'scanner.dart';

class ScannerEndpoint extends Endpoint {
  Future<String> poll(Session session, String key, String reply) async =>
      exchange(key, reply);
}
