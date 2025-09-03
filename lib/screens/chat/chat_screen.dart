// lib/screens/chat/chat_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/chat/message_bubble.dart';
import '../../widgets/chat/chat_input.dart';
import '../../widgets/chat/typing_indicator.dart';
import '../../widgets/common/loading_widget.dart';

class ChatScreen extends StatefulWidget {
  final String? conversationId;

  const ChatScreen({
    super.key,
    this.conversationId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  bool _isComposing = false;

  @override
  void initState() {
    super.initState();
    _initializeChat();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _initializeChat() {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (authProvider.currentUser == null) {
      context.goToLogin();
      return;
    }

    if (widget.conversationId != null) {
      // Load existing conversation
      chatProvider.setActiveConversation(widget.conversationId!);
    } else {
      // Clear active conversation for new chat
      chatProvider.clearCurrentChat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          if (chatProvider.isLoading) {
            return const LoadingWidget(
              message: 'Đang tải cuộc trò chuyện...',
            );
          }

          return Column(
            children: [
              // Messages list
              Expanded(child: _buildMessagesList(chatProvider)),

              // Typing indicator
              if (chatProvider.isTyping) _buildTypingIndicator(),

              // Message input
              _buildMessageInput(chatProvider),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Consumer<ChatProvider>(
        builder: (context, chatProvider, child) {
          final conversation = chatProvider.activeConversation;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                conversation?.title ?? 'Chat với AI',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (conversation != null)
                Text(
                  '${conversation.messageCount} tin nhắn',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
            ],
          );
        },
      ),
      actions: [
        // Conversation options
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'new_chat',
              child: Row(
                children: [
                  Icon(Icons.add_comment_outlined),
                  SizedBox(width: 12),
                  Text('Chat mới'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'history',
              child: Row(
                children: [
                  Icon(Icons.history),
                  SizedBox(width: 12),
                  Text('Lịch sử chat'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'clear',
              child: Row(
                children: [
                  Icon(Icons.clear_all),
                  SizedBox(width: 12),
                  Text('Xóa cuộc trò chuyện'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildMessagesList(ChatProvider chatProvider) {
    final messages = chatProvider.messages;

    if (messages.isEmpty) {
      return _buildWelcomeScreen();
    }

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];
        final isLastMessage = index == messages.length - 1;

        return Padding(
          padding: EdgeInsets.only(
            bottom: isLastMessage ? 16 : 8,
          ),
          child: MessageBubble(
            message: message,
            onRetry: message.isError ? () => _retryMessage(message) : null,
          ),
        );
      },
    );
  }

  Widget _buildWelcomeScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 40),

          // AI Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: AppColors.primaryGradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.smart_toy,
              size: 40,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            'AI Trợ lý Pháp luật',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),

          const SizedBox(height: 8),

          Text(
            'Tôi có thể giúp bạn tra cứu pháp luật, soạn thảo hợp đồng và tư vấn các vấn đề pháp lý.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 32),

          // Quick action suggestions
          _buildQuickActionSuggestions(),
        ],
      ),
    );
  }

  Widget _buildQuickActionSuggestions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Gợi ý câu hỏi:',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 16),
        ...AppConstants.quickActions.map(
          (action) => _buildSuggestionTile(action),
        ),
      ],
    );
  }

  Widget _buildSuggestionTile(Map<String, String> action) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => _handleSuggestionTap(action['query']!),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    _getActionIcon(action['title']!),
                    size: 20,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      action['title']!,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: AppColors.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                action['description']!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: const TypingIndicator(),
    );
  }

  Widget _buildMessageInput(ChatProvider chatProvider) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ChatInput(
            controller: _messageController,
            onSendMessage: _handleSendMessage,
            isEnabled: !chatProvider.isSending,
            isComposing: _isComposing,
            onComposingChanged: (composing) {
              setState(() {
                _isComposing = composing;
              });
            },
          ),
        ),
      ),
    );
  }

  // Event handlers
  void _handleSendMessage(String message) async {
    if (message.trim().isEmpty) return;

    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (authProvider.currentUser == null) {
      Fluttertoast.showToast(
        msg: 'Vui lòng đăng nhập để tiếp tục',
        backgroundColor: AppColors.error,
      );
      return;
    }

    // Create new conversation if needed
    if (chatProvider.activeConversation == null) {
      final conversation = await chatProvider.createConversation(
        authProvider.currentUser!.uid,
        'Cuộc trò chuyện mới',
      );

      if (conversation == null) {
        Fluttertoast.showToast(
          msg: 'Lỗi tạo cuộc trò chuyện mới',
          backgroundColor: AppColors.error,
        );
        return;
      }
    }

    // Send message
    final success = await chatProvider.sendMessage(message);

    if (success) {
      _messageController.clear();
      _scrollToBottom();
    } else {
      if (chatProvider.errorMessage != null) {
        Fluttertoast.showToast(
          msg: chatProvider.errorMessage!,
          backgroundColor: AppColors.error,
        );
      }
    }
  }

  void _handleSuggestionTap(String query) {
    _messageController.text = query;
    _handleSendMessage(query);
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'new_chat':
        _startNewChat();
        break;
      case 'history':
        context.goToChatHistory();
        break;
      case 'clear':
        _confirmClearConversation();
        break;
    }
  }

  void _startNewChat() {
    final chatProvider = context.read<ChatProvider>();
    chatProvider.clearCurrentChat();

    setState(() {
      _messageController.clear();
    });

    Fluttertoast.showToast(
      msg: 'Đã bắt đầu cuộc trò chuyện mới',
      backgroundColor: AppColors.success,
    );
  }

  void _confirmClearConversation() {
    final chatProvider = context.read<ChatProvider>();
    final conversation = chatProvider.activeConversation;

    if (conversation == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa cuộc trò chuyện'),
        content: Text(
          'Bạn có chắc chắn muốn xóa cuộc trò chuyện "${conversation.title}"?\n\nHành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () => _deleteConversation(conversation.id),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onError,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }

  void _deleteConversation(String conversationId) async {
    Navigator.pop(context); // Close dialog

    final chatProvider = context.read<ChatProvider>();
    final success = await chatProvider.deleteConversation(conversationId);

    if (success) {
      Fluttertoast.showToast(
        msg: 'Đã xóa cuộc trò chuyện',
        backgroundColor: AppColors.success,
      );
      _startNewChat();
    } else {
      Fluttertoast.showToast(
        msg: 'Lỗi xóa cuộc trò chuyện',
        backgroundColor: AppColors.error,
      );
    }
  }

  void _retryMessage(message) async {
    final chatProvider = context.read<ChatProvider>();

    // Remove error message and retry
    final success = await chatProvider.sendMessage(message.content);

    if (!success && chatProvider.errorMessage != null) {
      Fluttertoast.showToast(
        msg: chatProvider.errorMessage!,
        backgroundColor: AppColors.error,
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  IconData _getActionIcon(String title) {
    switch (title) {
      case 'Tra cứu Luật Lao động':
        return Icons.work_outline;
      case 'Soạn hợp đồng':
        return Icons.description_outlined;
      case 'Thủ tục hành chính':
        return Icons.assignment_outlined;
      case 'Tư vấn pháp lý':
        return Icons.support_agent_outlined;
      default:
        return Icons.help_outline;
    }
  }
}
