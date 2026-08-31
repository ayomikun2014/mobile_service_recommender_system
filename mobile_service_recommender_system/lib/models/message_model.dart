class MessageModel {
  const MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.text = '',
    this.imageUrl,
    this.audioUrl,
    this.type = 'text',
    this.isRead = false,
    required this.createdAt,
  });

  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final String? imageUrl;
  final String? audioUrl;
  final String type;
  final bool isRead;
  final DateTime createdAt;

  factory MessageModel.fromMap(Map<String, dynamic> map, {String? id}) {
    final imageUrl = (map['imageUrl'] ?? map['image_url']) as String?;
    return MessageModel(
      id: id ?? map['id'] as String? ?? '',
      // Shared column is `conversation_id`.
      chatId: (map['conversation_id'] ?? map['chatId'] ?? map['chat_id']) as String? ??
          '',
      senderId: (map['senderId'] ?? map['sender_id']) as String? ?? '',
      // Shared column is `content`.
      text: (map['content'] ?? map['text']) as String? ?? '',
      imageUrl: imageUrl,
      audioUrl: (map['audioUrl'] ?? map['audio_url']) as String?,
      // No `type` column on the shared table — infer it from the payload.
      type: map['type'] as String? ??
          ((imageUrl != null && imageUrl.isNotEmpty) ? 'image' : 'text'),
      isRead: (map['isRead'] ?? map['is_read']) as bool? ?? false,
      createdAt: _parseDate(map['createdAt'] ?? map['created_at']),
    );
  }

  /// [recipientId] is required by the shared table (NOT NULL) and is supplied
  /// by ChatService, which derives it from the thread id.
  Map<String, dynamic> toMap({String? recipientId, String senderName = ''}) => {
        'id': id,
        'conversation_id': chatId,
        'sender_id': senderId,
        'sender_name': senderName,
        'recipient_id': ?recipientId,
        'content': text,
        'image_url': imageUrl,
        'is_read': isRead,
        'created_at': createdAt.toIso8601String(),
      };

  static DateTime _parseDate(dynamic value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
