// lib/screens/chat/chat_history_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../providers/auth_provider.dart';
import '../../providers/chat_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';
  bool _isSelectionMode = false;
  final Set<String> _selectedConversations = {};

  @override
  void initState() {
    super.initState();
    _loadConversations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadConversations() {
    final authProvider = context.read<AuthProvider>();
    final chatProvider = context.read<ChatProvider>();

    if (authProvider.currentUser != null) {
      chatProvider.loadConversations(authProvider.currentUser!.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: Column(
        children: [
          // Search section
          _buildSearchSection(),

          // Content
          Expanded(
            child: Consumer<ChatProvider>(
              builder: (context, chatProvider, child) {
                if (chatProvider.isLoading) {
                  return const LoadingWidget(
                    message: 'Đang tải lịch sử chat...',
                  );
                }

                final conversations = _getFilteredConversations(chatProvider);

                if (conversations.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildConversationsList(conversations, chatProvider);
              },
            ),
          ),
        ],
      ),

      // Floating action button
      floatingActionButton:
          _isSelectionMode ? null : _buildFloatingActionButton(),

      // Bottom bar for selection mode
      bottomNavigationBar: _isSelectionMode ? _buildSelectionBottomBar() : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(_isSelectionMode
          ? '${_selectedConversations.length} đã chọn'
          : 'Lịch sử chat'),
      leading: _isSelectionMode
          ? IconButton(
              icon: const Icon(Icons.close),
              onPressed: _exitSelectionMode,
            )
          : null,
      actions: [
        if (_isSelectionMode) ...[
          TextButton(
            onPressed: _selectAll,
            child: const Text('Chọn tất cả'),
          ),
        ] else ...[
          IconButton(
            icon: const Icon(Icons.select_all),
            onPressed: _enterSelectionMode,
            tooltip: 'Chọn nhiều',
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'refresh',
                child: Row(
                  children: [
                    Icon(Icons.refresh),
                    SizedBox(width: 12),
                    Text('Làm mới'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(Icons.download),
                    SizedBox(width: 12),
                    Text('Xuất dữ liệu'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Row(
                  children: [
                    Icon(Icons.clear_all),
                    SizedBox(width: 12),
                    Text('Xóa tất cả'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSearchSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: SearchTextField(
        controller: _searchController,
        hint: 'Tìm kiếm cuộc trò chuyện...',
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        onClear: () {
          setState(() {
            _searchQuery = '';
          });
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    if (_searchQuery.isNotEmpty) {
      return _buildNoSearchResults();
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.chat_bubble_outline,
              size: 64,
              color: AppColors.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Chưa có cuộc trò chuyện nào',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Bắt đầu chat với AI để tạo lịch sử trò chuyện',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.goToChat(),
              icon: const Icon(Icons.add_comment),
              label: const Text('Bắt đầu chat'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoSearchResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.onSurfaceVariant.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy cuộc trò chuyện',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Thử tìm kiếm với từ khóa khác',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                });
              },
              child: const Text('Xóa tìm kiếm'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConversationsList(
      List<dynamic> conversations, ChatProvider chatProvider) {
    return RefreshIndicator(
      onRefresh: _refreshConversations,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: conversations.length,
        itemBuilder: (context, index) {
          final conversation = conversations[index];
          final isSelected = _selectedConversations.contains(conversation.id);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child:
                _buildConversationItem(conversation, isSelected, chatProvider),
          );
        },
      ),
    );
  }

  Widget _buildConversationItem(
      conversation, bool isSelected, ChatProvider chatProvider) {
    return Card(
      elevation: isSelected ? 4 : 2,
      color: isSelected ? AppColors.primaryContainer.withOpacity(0.3) : null,
      child: InkWell(
        onTap: () => _handleConversationTap(conversation),
        onLongPress: () => _handleConversationLongPress(conversation.id),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Selection checkbox
              if (_isSelectionMode) ...[
                Checkbox(
                  value: isSelected,
                  onChanged: (_) => _toggleSelection(conversation.id),
                  activeColor: AppColors.primary,
                ),
                const SizedBox(width: 12),
              ],

              // Conversation avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.chat_bubble_outline,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),

              const SizedBox(width: 16),

              // Conversation info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            conversation.title,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),

                        // Favorite icon
                        if (conversation.isFavorite)
                          const Icon(
                            Icons.favorite,
                            size: 16,
                            color: AppColors.error,
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      conversation.preview.isEmpty
                          ? 'Chưa có tin nhắn'
                          : conversation.preview,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.message,
                          size: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${conversation.messageCount} tin nhắn',
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                        ),
                        const Spacer(),
                        Text(
                          conversation.formattedTime,
                          style:
                              Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurfaceVariant,
                                  ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action button
              if (!_isSelectionMode) ...[
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (action) => _handleConversationAction(
                      action, conversation, chatProvider),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'favorite',
                      child: Row(
                        children: [
                          Icon(
                            conversation.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: conversation.isFavorite
                                ? AppColors.error
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Text(conversation.isFavorite
                              ? 'Bỏ yêu thích'
                              : 'Yêu thích'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: AppColors.error),
                          SizedBox(width: 12),
                          Text('Xóa', style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
                  ],
                  child: Icon(
                    Icons.more_vert,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton(
      onPressed: () => context.goToChat(),
      child: const Icon(Icons.add_comment),
    );
  }

  Widget _buildSelectionBottomBar() {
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
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.favorite),
                  label: const Text('Yêu thích'),
                  onPressed:
                      _selectedConversations.isEmpty ? null : _favoriteSelected,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.delete),
                  label: const Text('Xóa'),
                  onPressed:
                      _selectedConversations.isEmpty ? null : _deleteSelected,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: AppColors.onError,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Helper methods
  List<dynamic> _getFilteredConversations(ChatProvider chatProvider) {
    if (_searchQuery.isEmpty) {
      return chatProvider.conversations;
    }
    return chatProvider.searchConversations(_searchQuery);
  }

  // Event handlers
  void _handleConversationTap(conversation) {
    if (_isSelectionMode) {
      _toggleSelection(conversation.id);
    } else {
      context.goToChat(conversationId: conversation.id);
    }
  }

  void _handleConversationLongPress(String conversationId) {
    if (!_isSelectionMode) {
      _enterSelectionMode();
    }
    _toggleSelection(conversationId);
  }

  void _handleConversationAction(
      String action, conversation, ChatProvider chatProvider) {
    switch (action) {
      case 'favorite':
        _toggleFavorite(conversation.id, chatProvider);
        break;
      case 'delete':
        _confirmDeleteConversation(conversation, chatProvider);
        break;
    }
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'refresh':
        _loadConversations();
        break;
      case 'export':
        _exportConversations();
        break;
      case 'clear_all':
        _confirmClearAll();
        break;
    }
  }

  void _enterSelectionMode() {
    setState(() {
      _isSelectionMode = true;
      _selectedConversations.clear();
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedConversations.clear();
    });
  }

  void _toggleSelection(String conversationId) {
    setState(() {
      if (_selectedConversations.contains(conversationId)) {
        _selectedConversations.remove(conversationId);
      } else {
        _selectedConversations.add(conversationId);
      }
    });
  }

  void _selectAll() {
    final chatProvider = context.read<ChatProvider>();
    setState(() {
      _selectedConversations.clear();
      _selectedConversations.addAll(
        chatProvider.conversations.map((conv) => conv.id),
      );
    });
  }

  void _toggleFavorite(String conversationId, ChatProvider chatProvider) async {
    final success = await chatProvider.toggleFavorite(conversationId);

    if (success) {
      Fluttertoast.showToast(
        msg: 'Đã cập nhật yêu thích',
        backgroundColor: AppColors.success,
      );
    } else {
      Fluttertoast.showToast(
        msg: 'Lỗi cập nhật yêu thích',
        backgroundColor: AppColors.error,
      );
    }
  }

  void _confirmDeleteConversation(conversation, ChatProvider chatProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa cuộc trò chuyện'),
        content: Text('Bạn có chắc chắn muốn xóa "${conversation.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _deleteConversation(conversation.id, chatProvider);
            },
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

  void _deleteConversation(
      String conversationId, ChatProvider chatProvider) async {
    final success = await chatProvider.deleteConversation(conversationId);

    if (success) {
      Fluttertoast.showToast(
        msg: 'Đã xóa cuộc trò chuyện',
        backgroundColor: AppColors.success,
      );
    } else {
      Fluttertoast.showToast(
        msg: 'Lỗi xóa cuộc trò chuyện',
        backgroundColor: AppColors.error,
      );
    }
  }

  void _favoriteSelected() async {
    final chatProvider = context.read<ChatProvider>();

    for (final conversationId in _selectedConversations) {
      await chatProvider.toggleFavorite(conversationId);
    }

    _exitSelectionMode();
    Fluttertoast.showToast(
      msg:
          'Đã cập nhật yêu thích cho ${_selectedConversations.length} cuộc trò chuyện',
      backgroundColor: AppColors.success,
    );
  }

  void _deleteSelected() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa cuộc trò chuyện'),
        content: Text(
          'Bạn có chắc chắn muốn xóa ${_selectedConversations.length} cuộc trò chuyện đã chọn?\n\nHành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _performBulkDelete();
            },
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

  void _performBulkDelete() async {
    final chatProvider = context.read<ChatProvider>();
    final selectedIds = _selectedConversations.toList();

    _exitSelectionMode();

    // TODO: Implement bulk delete in ChatProvider
    for (final conversationId in selectedIds) {
      await chatProvider.deleteConversation(conversationId);
    }

    Fluttertoast.showToast(
      msg: 'Đã xóa ${selectedIds.length} cuộc trò chuyện',
      backgroundColor: AppColors.success,
    );
  }

  void _exportConversations() {
    // TODO: Implement export functionality
    Fluttertoast.showToast(
      msg: 'Tính năng xuất dữ liệu sẽ được bổ sung',
      backgroundColor: AppColors.info,
    );
  }

  void _confirmClearAll() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xóa tất cả cuộc trò chuyện'),
        content: const Text(
          'Bạn có chắc chắn muốn xóa TẤT CẢ lịch sử chat?\n\nHành động này không thể hoàn tác.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _clearAllConversations();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.onError,
            ),
            child: const Text('Xóa tất cả'),
          ),
        ],
      ),
    );
  }

  void _clearAllConversations() async {
    final chatProvider = context.read<ChatProvider>();

    // TODO: Implement clear all in ChatProvider
    final allConversations = chatProvider.conversations;
    for (final conversation in allConversations) {
      await chatProvider.deleteConversation(conversation.id);
    }

    Fluttertoast.showToast(
      msg: 'Đã xóa tất cả lịch sử chat',
      backgroundColor: AppColors.success,
    );
  }

  Future<void> _refreshConversations() async {
    _loadConversations();
  }
}
