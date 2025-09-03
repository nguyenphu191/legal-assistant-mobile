// lib/providers/chat_provider.dart
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import 'package:logger/logger.dart';

import '../models/message_model.dart';
import '../models/user_model.dart';
import '../core/constants/app_constants.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ChatService _chatService = ChatService();
  final Uuid _uuid = const Uuid();
  final Logger _logger = Logger();

  // State variables
  List<ConversationModel> _conversations = [];
  ConversationModel? _activeConversation;
  List<MessageModel> _messages = [];
  bool _isLoading = false;
  bool _isSending = false;
  bool _isTyping = false;
  String? _errorMessage;

  // Getters
  List<ConversationModel> get conversations => _conversations;
  ConversationModel? get activeConversation => _activeConversation;
  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  bool get isSending => _isSending;
  bool get isTyping => _isTyping;
  String? get errorMessage => _errorMessage;

  /// Tải danh sách cuộc trò chuyện của user
  Future<void> loadConversations(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.conversationsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('updatedAt', descending: true)
          .limit(50) // Giới hạn 50 cuộc trò chuyện gần nhất
          .get();

      _conversations = querySnapshot.docs
          .map((doc) => ConversationModel.fromFirestore(doc))
          .toList();

      _logger
          .i('Loaded ${_conversations.length} conversations for user: $userId');
    } catch (e) {
      _logger.e('Failed to load conversations: $e');
      _setError('Lỗi tải danh sách cuộc trò chuyện');
    } finally {
      _setLoading(false);
    }
  }

  /// Tạo cuộc trò chuyện mới
  Future<ConversationModel?> createConversation(String userId, String s,
      {String? initialMessage}) async {
    _clearError();

    try {
      final now = DateTime.now();
      String title = 'Cuộc trò chuyện mới';
      String preview = '';

      // Nếu có tin nhắn đầu tiên, dùng làm title và preview
      if (initialMessage != null && initialMessage.isNotEmpty) {
        title = initialMessage.length > 50
            ? '${initialMessage.substring(0, 50)}...'
            : initialMessage;
        preview = initialMessage.length > 100
            ? '${initialMessage.substring(0, 100)}...'
            : initialMessage;
      }

      final conversationData = {
        'title': title,
        'preview': preview,
        'userId': userId,
        'isFavorite': false,
        'tags': <String>[],
        'messageCount': 0,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      };

      final docRef = await _firestore
          .collection(AppConstants.conversationsCollection)
          .add(conversationData);

      final conversation = ConversationModel(
        id: docRef.id,
        title: title,
        preview: preview,
        userId: userId,
        isFavorite: false,
        tags: [],
        createdAt: now,
        updatedAt: now,
        messageCount: 0,
      );

      // Thêm vào đầu danh sách
      _conversations.insert(0, conversation);
      _activeConversation = conversation;
      _messages.clear();

      _logger.i('Created conversation: ${conversation.id}');
      notifyListeners();

      return conversation;
    } catch (e) {
      _logger.e('Failed to create conversation: $e');
      _setError('Lỗi tạo cuộc trò chuyện mới');
      notifyListeners();
      return null;
    }
  }

  /// Chọn cuộc trò chuyện đang hoạt động
  Future<void> setActiveConversation(String conversationId) async {
    _clearError();

    try {
      final conversation = _conversations.firstWhere(
        (conv) => conv.id == conversationId,
      );

      _activeConversation = conversation;
      await _loadMessages(conversationId);

      _logger.i('Set active conversation: $conversationId');
    } catch (e) {
      _logger.e('Failed to set active conversation: $e');
      _setError('Lỗi tải cuộc trò chuyện');
    }

    notifyListeners();
  }

  /// Tải tin nhắn của cuộc trò chuyện
  Future<void> _loadMessages(String conversationId) async {
    try {
      final querySnapshot = await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .collection(AppConstants.messagesCollection)
          .orderBy('timestamp', descending: false)
          .limit(AppConstants.maxMessagesPerConversation)
          .get();

      _messages = querySnapshot.docs
          .map((doc) => MessageModel.fromFirestore(doc))
          .toList();

      _logger.i(
          'Loaded ${_messages.length} messages for conversation: $conversationId');
    } catch (e) {
      _logger.e('Failed to load messages: $e');
      _setError('Lỗi tải tin nhắn');
    }
  }

  /// Gửi tin nhắn
  Future<bool> sendMessage(String content,
      {List<MessageAttachment>? attachments}) async {
    if (_activeConversation == null || content.trim().isEmpty) {
      return false;
    }

    if (content.length > AppConstants.maxMessageLength) {
      _setError(
          'Tin nhắn quá dài (tối đa ${AppConstants.maxMessageLength} ký tự)');
      return false;
    }

    _setSending(true);
    _clearError();

    try {
      final now = DateTime.now();
      final messageId = _uuid.v4();

      // Tạo tin nhắn của user
      final userMessage = MessageModel(
        id: messageId,
        conversationId: _activeConversation!.id,
        type: 'user',
        content: content.trim(),
        timestamp: now,
        attachments: attachments ?? [],
      );

      // Thêm vào UI ngay lập tức để UX tốt hơn
      _messages.add(userMessage);
      notifyListeners();

      // Lưu tin nhắn user vào Firestore
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(_activeConversation!.id)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .set(userMessage.toFirestore());

      // Cập nhật thông tin cuộc trò chuyện
      await _updateConversationInfo(_activeConversation!.id, content, now);

      // Gọi AI để lấy phản hồi
      await _getAssistantResponse(content);

      _logger.i('Message sent successfully');
      return true;
    } catch (e) {
      _logger.e('Failed to send message: $e');
      _setError('Lỗi gửi tin nhắn');

      // Xóa tin nhắn khỏi UI nếu gửi thất bại
      if (_messages.isNotEmpty && _messages.last.content == content.trim()) {
        _messages.removeLast();
        notifyListeners();
      }

      return false;
    } finally {
      _setSending(false);
    }
  }

  /// Cập nhật thông tin cuộc trò chuyện
  Future<void> _updateConversationInfo(
      String conversationId, String lastMessage, DateTime updatedAt) async {
    try {
      final updates = {
        'preview': lastMessage.length > 100
            ? '${lastMessage.substring(0, 100)}...'
            : lastMessage,
        'updatedAt': Timestamp.fromDate(updatedAt),
        'messageCount': FieldValue.increment(1),
      };

      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update(updates);

      // Cập nhật conversation trong danh sách local
      final index =
          _conversations.indexWhere((conv) => conv.id == conversationId);
      if (index != -1) {
        _conversations[index] = _conversations[index].copyWith(
          preview: updates['preview'] as String,
          updatedAt: updatedAt,
          messageCount: _conversations[index].messageCount + 1,
        );

        // Di chuyển conversation lên đầu danh sách
        if (index > 0) {
          final conversation = _conversations.removeAt(index);
          _conversations.insert(0, conversation);
        }
      }
    } catch (e) {
      _logger.e('Failed to update conversation info: $e');
    }
  }

  /// Lấy phản hồi từ AI
  Future<void> _getAssistantResponse(String userMessage) async {
    if (_activeConversation == null) return;

    _setTyping(true);

    try {
      // Simulate typing delay
      await Future.delayed(AppConstants.typingDelay);

      // Gọi AI service để lấy phản hồi
      final assistantResponse = await _chatService.getAIResponse(
        userMessage,
        _messages, // Gửi context của cuộc trò chuyện
      );

      final now = DateTime.now();
      final messageId = _uuid.v4();

      final assistantMessage = MessageModel(
        id: messageId,
        conversationId: _activeConversation!.id,
        type: 'assistant',
        content: assistantResponse,
        timestamp: now,
        attachments: [],
      );

      // Thêm vào UI
      _messages.add(assistantMessage);
      notifyListeners();

      // Lưu vào Firestore
      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(_activeConversation!.id)
          .collection(AppConstants.messagesCollection)
          .doc(messageId)
          .set(assistantMessage.toFirestore());

      // Cập nhật conversation info
      await _updateConversationInfo(
          _activeConversation!.id, assistantResponse, now);

      _logger.i('Assistant response saved successfully');
    } catch (e) {
      _logger.e('Failed to get assistant response: $e');
      _setError('Lỗi nhận phản hồi từ AI');
    } finally {
      _setTyping(false);
    }
  }

  /// Xóa cuộc trò chuyện
  Future<bool> deleteConversation(String conversationId) async {
    _clearError();

    try {
      // Xóa tất cả tin nhắn trong cuộc trò chuyện
      final messagesQuery = await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .collection(AppConstants.messagesCollection)
          .get();

      final batch = _firestore.batch();

      for (final doc in messagesQuery.docs) {
        batch.delete(doc.reference);
      }

      // Xóa cuộc trò chuyện
      batch.delete(_firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId));

      await batch.commit();

      // Xóa khỏi danh sách local
      _conversations.removeWhere((conv) => conv.id == conversationId);

      // Nếu đang active thì clear
      if (_activeConversation?.id == conversationId) {
        _activeConversation = null;
        _messages.clear();
      }

      _logger.i('Conversation deleted: $conversationId');
      notifyListeners();
      return true;
    } catch (e) {
      _logger.e('Failed to delete conversation: $e');
      _setError('Lỗi xóa cuộc trò chuyện');
      return false;
    }
  }

  /// Toggle favorite conversation
  Future<bool> toggleFavorite(String conversationId) async {
    try {
      final index =
          _conversations.indexWhere((conv) => conv.id == conversationId);
      if (index == -1) return false;

      final conversation = _conversations[index];
      final newFavoriteStatus = !conversation.isFavorite;

      await _firestore
          .collection(AppConstants.conversationsCollection)
          .doc(conversationId)
          .update({'isFavorite': newFavoriteStatus});

      // Cập nhật local
      _conversations[index] =
          conversation.copyWith(isFavorite: newFavoriteStatus);

      notifyListeners();
      _logger.i('Conversation favorite toggled: $conversationId');
      return true;
    } catch (e) {
      _logger.e('Failed to toggle favorite: $e');
      _setError('Lỗi cập nhật yêu thích');
      return false;
    }
  }

  /// Tìm kiếm cuộc trò chuyện
  List<ConversationModel> searchConversations(String query) {
    if (query.trim().isEmpty) return _conversations;

    final lowerQuery = query.toLowerCase();
    return _conversations
        .where((conv) =>
            conv.title.toLowerCase().contains(lowerQuery) ||
            conv.preview.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Clear current chat
  void clearCurrentChat() {
    _activeConversation = null;
    _messages.clear();
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  void _setSending(bool value) {
    if (_isSending != value) {
      _isSending = value;
      notifyListeners();
    }
  }

  void _setTyping(bool value) {
    if (_isTyping != value) {
      _isTyping = value;
      notifyListeners();
    }
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void clearError() {
    _clearError();
  }
}
