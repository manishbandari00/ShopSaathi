/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class ShopRecord
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ShopRecord._({
    this.id,
    required this.owner,
    required this.revision,
    required this.payload,
  });

  factory ShopRecord({
    int? id,
    required String owner,
    required int revision,
    required String payload,
  }) = _ShopRecordImpl;

  factory ShopRecord.fromJson(Map<String, dynamic> jsonSerialization) {
    return ShopRecord(
      id: jsonSerialization['id'] as int?,
      owner: jsonSerialization['owner'] as String,
      revision: jsonSerialization['revision'] as int,
      payload: jsonSerialization['payload'] as String,
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  String owner;

  int revision;

  String payload;

  /// Returns a shallow copy of this [ShopRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ShopRecord copyWith({
    int? id,
    String? owner,
    int? revision,
    String? payload,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ShopRecord',
      if (id != null) 'id': id,
      'owner': owner,
      'revision': revision,
      'payload': payload,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ShopRecord',
      if (id != null) 'id': id,
      'owner': owner,
      'revision': revision,
      'payload': payload,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ShopRecordImpl extends ShopRecord {
  _ShopRecordImpl({
    int? id,
    required String owner,
    required int revision,
    required String payload,
  }) : super._(
         id: id,
         owner: owner,
         revision: revision,
         payload: payload,
       );

  /// Returns a shallow copy of this [ShopRecord]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ShopRecord copyWith({
    Object? id = _Undefined,
    String? owner,
    int? revision,
    String? payload,
  }) {
    return ShopRecord(
      id: id is int? ? id : this.id,
      owner: owner ?? this.owner,
      revision: revision ?? this.revision,
      payload: payload ?? this.payload,
    );
  }
}
