/// A chat thread on the shared `conversations` table.
///
/// That table stores the two sides as `client_id`/`artisan_id` rather than a
/// participant array. Both apps build the row id the same way — the two user
/// ids sorted and joined with `_` — and both assign the sorted-first id to
/// `client_id`, so threads created in either app line up exactly.
class ChatThread {
  const ChatThread({
    required this.id,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCounts = const {},
  });

  final String id;
  final List<String> participantIds;
  final String? lastMessage;
  final DateTime? lastMessageAt;
  final Map<String, int> unreadCounts;

  factory ChatThread.fromMap(Map<String, dynamic> map, {String? id}) {
    final clientId = (map['client_id'] as String?) ?? '';
    final artisanId = (map['artisan_id'] as String?) ?? '';

    // Prefer the shared table's two columns; fall back to a participant array
    // if this row was written by an older build.
    final participants = (clientId.isNotEmpty || artisanId.isNotEmpty)
        ? <String>[
            if (clientId.isNotEmpty) clientId,
            if (artisanId.isNotEmpty) artisanId,
          ]
        : List<String>.from(
            (map['participantIds'] ?? map['participant_ids']) as List? ??
                const [],
          );

    final unreadRaw =
        (map['unreadCounts'] ?? map['unread_counts'])
            as Map<String, dynamic>? ??
        {};
    final unread = unreadRaw.isNotEmpty
        ? unreadRaw.map((k, v) => MapEntry(k, (v as num).toInt()))
        : <String, int>{
            if (clientId.isNotEmpty)
              clientId: ((map['unread_count_client'] as num?) ?? 0).toInt(),
            if (artisanId.isNotEmpty)
              artisanId: ((map['unread_count_artisan'] as num?) ?? 0).toInt(),
          };

    return ChatThread(
      id: id ?? map['id'] as String? ?? '',
      participantIds: participants,
      lastMessage: (map['lastMessage'] ?? map['last_message']) as String?,
      lastMessageAt: _dateFrom(
        map['last_message_time'] ??
            map['lastMessageAt'] ??
            map['last_message_at'],
      ),
      unreadCounts: unread,
    );
  }

  Map<String, dynamic> toMap() {
    final sorted = [...participantIds]..sort();
    final clientId = sorted.isNotEmpty ? sorted.first : '';
    final artisanId = sorted.length > 1 ? sorted[1] : '';
    return {
      'id': id,
      'client_id': clientId,
      'artisan_id': artisanId,
      'last_message': lastMessage ?? '',
      'last_message_time': (lastMessageAt ?? DateTime.now()).toIso8601String(),
      if (clientId.isNotEmpty)
        'unread_count_client': unreadCounts[clientId] ?? 0,
      if (artisanId.isNotEmpty)
        'unread_count_artisan': unreadCounts[artisanId] ?? 0,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }

  static DateTime? _dateFrom(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
