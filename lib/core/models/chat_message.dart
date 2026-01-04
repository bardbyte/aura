import 'package:uuid/uuid.dart';

/// Chat message model
class ChatMessage {
  final String id;
  final String content;
  final MessageRole role;
  final DateTime timestamp;
  final MessageStatus status;
  final String? attachmentUrl;
  final AttachmentType? attachmentType;
  final Map<String, dynamic>? metadata;

  ChatMessage({
    String? id,
    required this.content,
    required this.role,
    DateTime? timestamp,
    this.status = MessageStatus.sent,
    this.attachmentUrl,
    this.attachmentType,
    this.metadata,
  })  : id = id ?? const Uuid().v4(),
        timestamp = timestamp ?? DateTime.now();

  ChatMessage copyWith({
    String? id,
    String? content,
    MessageRole? role,
    DateTime? timestamp,
    MessageStatus? status,
    String? attachmentUrl,
    AttachmentType? attachmentType,
    Map<String, dynamic>? metadata,
  }) {
    return ChatMessage(
      id: id ?? this.id,
      content: content ?? this.content,
      role: role ?? this.role,
      timestamp: timestamp ?? this.timestamp,
      status: status ?? this.status,
      attachmentUrl: attachmentUrl ?? this.attachmentUrl,
      attachmentType: attachmentType ?? this.attachmentType,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'content': content,
      'role': role.name,
      'timestamp': timestamp.toIso8601String(),
      'status': status.name,
      'attachment_url': attachmentUrl,
      'attachment_type': attachmentType?.name,
      'metadata': metadata,
    };
  }

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as String?,
      content: json['content'] as String,
      role: MessageRole.values.firstWhere(
        (e) => e.name == json['role'],
        orElse: () => MessageRole.user,
      ),
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'] as String)
          : null,
      status: MessageStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => MessageStatus.sent,
      ),
      attachmentUrl: json['attachment_url'] as String?,
      attachmentType: json['attachment_type'] != null
          ? AttachmentType.values.firstWhere(
              (e) => e.name == json['attachment_type'],
              orElse: () => AttachmentType.document,
            )
          : null,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  // Factory for user message
  factory ChatMessage.user(String content, {String? attachmentUrl, AttachmentType? attachmentType}) {
    return ChatMessage(
      content: content,
      role: MessageRole.user,
      attachmentUrl: attachmentUrl,
      attachmentType: attachmentType,
    );
  }

  // Factory for assistant message
  factory ChatMessage.assistant(String content) {
    return ChatMessage(
      content: content,
      role: MessageRole.assistant,
    );
  }

  // Factory for system message
  factory ChatMessage.system(String content) {
    return ChatMessage(
      content: content,
      role: MessageRole.system,
    );
  }

  // Factory for loading/thinking state
  factory ChatMessage.thinking() {
    return ChatMessage(
      content: '',
      role: MessageRole.assistant,
      status: MessageStatus.pending,
    );
  }
}

enum MessageRole {
  user,
  assistant,
  system,
}

enum MessageStatus {
  pending,
  sent,
  delivered,
  error,
}

enum AttachmentType {
  document,
  image,
  audio,
  voice,
}
