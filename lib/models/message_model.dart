// lib/models/message_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ConversationModel {
  final String id;
  final String title;
  final String preview;
  final String userId;
  final bool isFavorite;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int messageCount;

  const ConversationModel({
    required this.id,
    required this.title,
    required this.preview,
    required this.userId,
    this.isFavorite = false,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.messageCount = 0,
  });

  factory ConversationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return ConversationModel(
      id: doc.id,
      title: data?['title'] ?? 'Cuộc trò chuyện mới',
      preview: data?['preview'] ?? '',
      userId: data?['userId'] ?? '',
      isFavorite: data?['isFavorite'] ?? false,
      tags: List<String>.from(data?['tags'] ?? []),
      createdAt: (data?['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data?['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      messageCount: data?['messageCount'] ?? 0,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'preview': preview,
      'userId': userId,
      'isFavorite': isFavorite,
      'tags': tags,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'messageCount': messageCount,
    };
  }

  ConversationModel copyWith({
    String? id,
    String? title,
    String? preview,
    String? userId,
    bool? isFavorite,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? messageCount,
  }) {
    return ConversationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      preview: preview ?? this.preview,
      userId: userId ?? this.userId,
      isFavorite: isFavorite ?? this.isFavorite,
      tags: tags ?? this.tags,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      messageCount: messageCount ?? this.messageCount,
    );
  }

  // Format thời gian hiển thị
  String get formattedTime {
    final now = DateTime.now();
    final difference = now.difference(updatedAt);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} ngày trước';
    } else {
      return '${updatedAt.day}/${updatedAt.month}/${updatedAt.year}';
    }
  }
}

class MessageModel {
  final String id;
  final String conversationId;
  final String type; // 'user' hoặc 'assistant'
  final String content;
  final DateTime timestamp;
  final List<MessageAttachment> attachments;
  final bool isError;
  final bool isTyping;

  const MessageModel({
    required this.id,
    required this.conversationId,
    required this.type,
    required this.content,
    required this.timestamp,
    this.attachments = const [],
    this.isError = false,
    this.isTyping = false,
  });

  factory MessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>?;

    return MessageModel(
      id: doc.id,
      conversationId: data?['conversationId'] ?? '',
      type: data?['type'] ?? 'user',
      content: data?['content'] ?? '',
      timestamp: (data?['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      attachments: (data?['attachments'] as List?)
              ?.map((a) => MessageAttachment.fromJson(a))
              .toList() ??
          [],
      isError: data?['isError'] ?? false,
    );
  }

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] ?? '',
      conversationId: json['conversationId'] ?? '',
      type: json['type'] ?? 'user',
      content: json['content'] ?? '',
      timestamp: json['timestamp'] != null
          ? DateTime.parse(json['timestamp'])
          : DateTime.now(),
      attachments: (json['attachments'] as List?)
              ?.map((a) => MessageAttachment.fromJson(a))
              .toList() ??
          [],
      isError: json['isError'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'conversationId': conversationId,
      'type': type,
      'content': content,
      'timestamp': Timestamp.fromDate(timestamp),
      'attachments': attachments.map((a) => a.toJson()).toList(),
      'isError': isError,
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'type': type,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'attachments': attachments.map((a) => a.toJson()).toList(),
      'isError': isError,
    };
  }

  MessageModel copyWith({
    String? id,
    String? conversationId,
    String? type,
    String? content,
    DateTime? timestamp,
    List<MessageAttachment>? attachments,
    bool? isError,
    bool? isTyping,
  }) {
    return MessageModel(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      type: type ?? this.type,
      content: content ?? this.content,
      timestamp: timestamp ?? this.timestamp,
      attachments: attachments ?? this.attachments,
      isError: isError ?? this.isError,
      isTyping: isTyping ?? this.isTyping,
    );
  }

  // Getter methods
  bool get isUser => type == 'user';
  bool get isAssistant => type == 'assistant';
  bool get hasAttachments => attachments.isNotEmpty;

  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  String get formattedDate {
    final now = DateTime.now();
    final messageDate =
        DateTime(timestamp.year, timestamp.month, timestamp.day);
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (messageDate == today) {
      return 'Hôm nay';
    } else if (messageDate == yesterday) {
      return 'Hôm qua';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }
}

class MessageAttachment {
  final String id;
  final String name;
  final String type; // 'image' hoặc 'document'
  final String url;
  final int? size;
  final String? mimeType;

  const MessageAttachment({
    required this.id,
    required this.name,
    required this.type,
    required this.url,
    this.size,
    this.mimeType,
  });

  factory MessageAttachment.fromJson(Map<String, dynamic> json) {
    return MessageAttachment(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? '',
      url: json['url'] ?? '',
      size: json['size'],
      mimeType: json['mimeType'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'url': url,
      'size': size,
      'mimeType': mimeType,
    };
  }

  bool get isImage => type == 'image';
  bool get isDocument => type == 'document';

  String get sizeFormatted {
    if (size == null) return '';

    if (size! < 1024) {
      return '${size} B';
    } else if (size! < 1024 * 1024) {
      return '${(size! / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(size! / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}
