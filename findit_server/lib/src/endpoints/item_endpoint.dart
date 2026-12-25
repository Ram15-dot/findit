import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Endpoint for creating, listing, updating, and deleting lost & found items.
class ItemEndpoint extends Endpoint {
  /// Validates and creates a new lost or found item report.
  Future<LostFoundItem> createItem(Session session, LostFoundItem item) async {
    final title = item.title.trim();
    final description = item.description.trim();
    final reportType = item.reportType.trim();
    final location = item.location.trim();
    final contactInfo = item.contactInfo.trim();

    if (title.isEmpty) {
      throw ArgumentError.value(
        item.title,
        'title',
        'Title must not be empty.',
      );
    }
    if (description.isEmpty) {
      throw ArgumentError.value(
        item.description,
        'description',
        'Description must not be empty.',
      );
    }
    if (location.isEmpty) {
      throw ArgumentError.value(
        item.location,
        'location',
        'Location must not be empty.',
      );
    }
    if (contactInfo.isEmpty) {
      throw ArgumentError.value(
        item.contactInfo,
        'contactInfo',
        'Contact info must not be empty.',
      );
    }
    if (reportType != 'lost' && reportType != 'found') {
      throw ArgumentError.value(
        item.reportType,
        'reportType',
        "Report type must be either 'lost' or 'found'.",
      );
    }

    final newItem = LostFoundItem(
      id: null,
      title: title,
      description: description,
      reportType: reportType,
      location: location,
      contactInfo: contactInfo,
      status: 'open',
      createdAt: DateTime.now().toUtc(),
      recoveredAt: null,
    );

    return LostFoundItem.db.insertRow(session, newItem);
  }

  /// Lists lost & found items ordered newest first with optional filters.
  Future<List<LostFoundItem>> listItems(
    Session session, {
    String? reportType,
    String? status,
    String? searchQuery,
  }) async {
    final normalizedReportType = reportType?.trim();
    final normalizedStatus = status?.trim();
    final normalizedQuery = searchQuery?.trim();

    final hasReportType =
        normalizedReportType != null && normalizedReportType.isNotEmpty;
    final hasStatus = normalizedStatus != null && normalizedStatus.isNotEmpty;
    final hasQuery = normalizedQuery != null && normalizedQuery.isNotEmpty;

    return LostFoundItem.db.find(
      session,
      where: (hasReportType || hasStatus || hasQuery)
          ? (t) {
              final filters = <Expression>[];
              if (hasReportType) {
                filters.add(t.reportType.equals(normalizedReportType));
              }
              if (hasStatus) {
                filters.add(t.status.equals(normalizedStatus));
              }
              if (hasQuery) {
                final escaped = normalizedQuery
                    .replaceAll(r'\', r'\\')
                    .replaceAll('%', r'\%')
                    .replaceAll('_', r'\_');
                final pattern = '%$escaped%';
                filters.add(
                  t.title.ilike(pattern) |
                      t.description.ilike(pattern) |
                      t.location.ilike(pattern),
                );
              }
              return filters.reduce((a, b) => a & b);
            }
          : null,
      orderBy: (t) => t.createdAt.desc(),
    );
  }

  /// Marks an existing item report as recovered with the current UTC time.
  Future<LostFoundItem> markRecovered(Session session, int id) async {
    final existing = await LostFoundItem.db.findById(session, id);
    if (existing == null) {
      throw ArgumentError.value(id, 'id', 'LostFoundItem not found.');
    }

    final updated = existing.copyWith(
      status: 'recovered',
      recoveredAt: DateTime.now().toUtc(),
    );

    return LostFoundItem.db.updateRow(session, updated);
  }

  /// Deletes an item report by [id], returning `true` if deleted or `false` if not found.
  Future<bool> deleteItem(Session session, int id) async {
    final existing = await LostFoundItem.db.findById(session, id);
    if (existing == null) {
      return false;
    }

    await LostFoundItem.db.deleteRow(session, existing);
    return true;
  }
}
