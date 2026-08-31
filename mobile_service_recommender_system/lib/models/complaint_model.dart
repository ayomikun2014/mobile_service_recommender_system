class ComplaintModel {
  const ComplaintModel({
    required this.id,
    required this.reporterId,
    required this.reporterName,
    this.againstUserId,
    required this.subject,
    required this.description,
    this.status = 'open',
    required this.createdAt,
    this.resolvedAt,
  });

  final String id;
  final String reporterId;
  final String reporterName;
  final String? againstUserId;
  final String subject;
  final String description;
  final String status;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  factory ComplaintModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ComplaintModel(
      id: id ?? map['id'] as String? ?? '',
      reporterId: (map['reporterId'] ?? map['reporter_id']) as String? ?? '',
      reporterName: (map['reporterName'] ?? map['reporter_name']) as String? ?? '',
      againstUserId: (map['againstUserId'] ?? map['against_user_id']) as String?,
      subject: map['subject'] as String? ?? '',
      description: map['description'] as String? ?? '',
      status: map['status'] as String? ?? 'open',
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
      resolvedAt: map['resolvedAt'] == null && map['resolved_at'] == null
          ? null
          : _parseDate(map['resolvedAt'] ?? map['resolved_at']),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'reporter_id': reporterId,
        'reporter_name': reporterName,
        'against_user_id': againstUserId,
        'subject': subject,
        'description': description,
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'resolved_at': resolvedAt?.toIso8601String(),
      };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
