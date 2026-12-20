import 'package:serverpod/serverpod.dart';
import 'store.dart';

class StoreEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;
  Future<String> load(Session session) => readShop(session);
  Future<String> submit(Session session, int revision, String request) =>
      writeShop(session, revision, request);
  Future<String> recognize(Session session, String image) =>
      readImage(session, image);
}
