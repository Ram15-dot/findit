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

/// A lost or found item report submitted on campus.
abstract class LostFoundItem
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LostFoundItem._({
    this.id,
    required this.title,
    required this.description,
    required this.reportType,
    required this.location,
    required this.contactInfo,
    required this.status,
    required this.createdAt,
    this.recoveredAt,
  });

  factory LostFoundItem({
    int? id,
    required String title,
    required String description,
    required String reportType,
    required String location,
    required String contactInfo,
    required String status,
    required DateTime createdAt,
    DateTime? recoveredAt,
  }) = _LostFoundItemImpl;

  factory LostFoundItem.fromJson(Map<String, dynamic> jsonSerialization) {
    return LostFoundItem(
      id: jsonSerialization['id'] as int?,
      title: jsonSerialization['title'] as String,
      description: jsonSerialization['description'] as String,
      reportType: jsonSerialization['reportType'] as String,
      location: jsonSerialization['location'] as String,
      contactInfo: jsonSerialization['contactInfo'] as String,
      status: jsonSerialization['status'] as String,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
      recoveredAt: jsonSerialization['recoveredAt'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(
              jsonSerialization['recoveredAt'],
            ),
    );
  }

  /// The database id, set if the object has been inserted into the
  /// database or if it has been fetched from the database. Otherwise,
  /// the id will be null.
  int? id;

  /// Short title describing the item.
  String title;

  /// Detailed description of the item.
  String description;

  /// Type of report ('lost' or 'found').
  String reportType;

  /// Campus location where the item was lost or found.
  String location;

  /// Contact details for the reporter.
  String contactInfo;

  /// Current status of the report ('open' or 'recovered').
  String status;

  /// UTC timestamp when the report was created.
  DateTime createdAt;

  /// UTC timestamp when the item was marked recovered, if applicable.
  DateTime? recoveredAt;

  /// Returns a shallow copy of this [LostFoundItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LostFoundItem copyWith({
    int? id,
    String? title,
    String? description,
    String? reportType,
    String? location,
    String? contactInfo,
    String? status,
    DateTime? createdAt,
    DateTime? recoveredAt = const _isc.$UndefinedDateTime(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LostFoundItem',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'reportType': reportType,
      'location': location,
      'contactInfo': contactInfo,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (recoveredAt != null) 'recoveredAt': recoveredAt?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LostFoundItem',
      if (id != null) 'id': id,
      'title': title,
      'description': description,
      'reportType': reportType,
      'location': location,
      'contactInfo': contactInfo,
      'status': status,
      'createdAt': createdAt.toJson(),
      if (recoveredAt != null) 'recoveredAt': recoveredAt?.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _LostFoundItemImpl extends LostFoundItem {
  _LostFoundItemImpl({
    int? id,
    required String title,
    required String description,
    required String reportType,
    required String location,
    required String contactInfo,
    required String status,
    required DateTime createdAt,
    DateTime? recoveredAt,
  }) : super._(
         id: id,
         title: title,
         description: description,
         reportType: reportType,
         location: location,
         contactInfo: contactInfo,
         status: status,
         createdAt: createdAt,
         recoveredAt: recoveredAt,
       );

  /// Returns a shallow copy of this [LostFoundItem]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LostFoundItem copyWith({
    Object? id = _Undefined,
    String? title,
    String? description,
    String? reportType,
    String? location,
    String? contactInfo,
    String? status,
    DateTime? createdAt,
    DateTime? recoveredAt = const _isc.$UndefinedDateTime(),
  }) {
    return LostFoundItem(
      id: id is int? ? id : this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reportType: reportType ?? this.reportType,
      location: location ?? this.location,
      contactInfo: contactInfo ?? this.contactInfo,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      recoveredAt: recoveredAt is _isc.UndefinedSentinel
          ? this.recoveredAt
          : recoveredAt,
    );
  }
}
