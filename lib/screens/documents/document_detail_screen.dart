// lib/screens/documents/document_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../providers/documents_provider.dart';
import '../../models/document_model.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/loading_widget.dart';

class DocumentDetailScreen extends StatefulWidget {
  final String documentId;

  const DocumentDetailScreen({
    super.key,
    required this.documentId,
  });

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  LegalDocumentModel? _document;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDocument();
  }

  void _loadDocument() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final document = await context
          .read<DocumentsProvider>()
          .getDocumentDetail(widget.documentId);

      if (mounted) {
        setState(() {
          _document = document;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Lỗi tải chi tiết văn bản';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton:
          _document != null ? _buildFloatingActionButton() : null,
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Chi tiết văn bản'),
      actions: [
        if (_document != null)
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'copy_link',
                child: Row(
                  children: [
                    Icon(Icons.link),
                    SizedBox(width: 12),
                    Text('Sao chép liên kết'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'copy_title',
                child: Row(
                  children: [
                    Icon(Icons.copy),
                    SizedBox(width: 12),
                    Text('Sao chép tiêu đề'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'share',
                child: Row(
                  children: [
                    Icon(Icons.share),
                    SizedBox(width: 12),
                    Text('Chia sẻ'),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const LoadingWidget(
        message: 'Đang tải chi tiết văn bản...',
      );
    }

    if (_errorMessage != null) {
      return _buildErrorState();
    }

    if (_document == null) {
      return _buildNotFoundState();
    }

    return _buildDocumentDetail();
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: AppColors.error,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.error,
                  ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadDocument,
              child: const Text('Thử lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotFoundState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.description_outlined,
              size: 64,
              color: AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy văn bản',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Văn bản có thể đã được xóa hoặc không tồn tại',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Quay lại'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentDetail() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          _buildHeaderCard(),

          const SizedBox(height: 16),

          // Metadata card
          _buildMetadataCard(),

          const SizedBox(height: 16),

          // Summary (if available)
          if (_document!.summary != null && _document!.summary!.isNotEmpty) ...[
            _buildSummaryCard(),
            const SizedBox(height: 16),
          ],

          // Content
          if (_document!.content != null && _document!.content!.isNotEmpty) ...[
            _buildContentCard(),
            const SizedBox(height: 16),
          ],

          // Tags (if available)
          if (_document!.tags != null && _document!.tags!.isNotEmpty) ...[
            _buildTagsCard(),
            const SizedBox(height: 16),
          ],

          // Related documents suggestion
          _buildRelatedDocuments(),

          // Bottom spacing for FAB
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Type and status row
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getTypeColor().withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _document!.typeIcon,
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _document!.type,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: _getTypeColor(),
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                _buildStatusBadge(),
              ],
            ),

            const SizedBox(height: 16),

            // Title
            Text(
              _document!.fullTitle,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface,
                    height: 1.3,
                  ),
            ),

            const SizedBox(height: 16),

            // Quick info chips
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_document!.number != null && _document!.number!.isNotEmpty)
                  _buildInfoChip(
                    icon: Icons.tag,
                    label: 'Số: ${_document!.number!}',
                  ),
                if (_document!.agency != null && _document!.agency!.isNotEmpty)
                  _buildInfoChip(
                    icon: Icons.account_balance,
                    label: _document!.agency!,
                  ),
                if (_document!.category != null &&
                    _document!.category!.isNotEmpty)
                  _buildInfoChip(
                    icon: Icons.category,
                    label: _getCategoryName(_document!.category!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMetadataCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Thông tin văn bản',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildMetadataRow(
              icon: Icons.calendar_today,
              label: 'Ngày ban hành',
              value: _document!.formattedPublishDate,
            ),
            _buildMetadataRow(
              icon: Icons.schedule,
              label: 'Ngày có hiệu lực',
              value: _document!.formattedEffectiveDate,
            ),
            _buildMetadataRow(
              icon: Icons.info,
              label: 'Trạng thái',
              value: _document!.statusText,
            ),
            if (_document!.agency != null && _document!.agency!.isNotEmpty)
              _buildMetadataRow(
                icon: Icons.account_balance,
                label: 'Cơ quan ban hành',
                value: _document!.agency!,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tóm tắt nội dung',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              _document!.summary!,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    height: 1.6,
                    color: AppColors.onSurface,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Nội dung văn bản',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () => _copyContent(),
                  tooltip: 'Sao chép nội dung',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.outline.withOpacity(0.5),
                ),
              ),
              child: Text(
                _document!.content!,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'Courier New',
                      height: 1.6,
                      color: AppColors.onSurface,
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Từ khóa',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _document!.tags!.map((tag) {
                return Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    tag,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRelatedDocuments() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tài liệu liên quan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Text(
              'Tìm thêm văn bản cùng loại hoặc cùng lĩnh vực để có cái nhìn toàn diện hơn.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.category, size: 18),
                    label: const Text('Cùng danh mục'),
                    onPressed: () => _searchRelated('category'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.description, size: 18),
                    label: const Text('Cùng loại'),
                    onPressed: () => _searchRelated('type'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge() {
    Color statusColor;
    String statusText;

    switch (_document!.status.toLowerCase()) {
      case 'active':
        statusColor = AppColors.activeStatus;
        statusText = 'Còn hiệu lực';
        break;
      case 'expired':
        statusColor = AppColors.expiredStatus;
        statusText = 'Hết hiệu lực';
        break;
      case 'draft':
        statusColor = AppColors.draftStatus;
        statusText = 'Bản thảo';
        break;
      default:
        statusColor = AppColors.onSurfaceVariant;
        statusText = _document!.statusText;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Text(
        statusText,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: statusColor,
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: AppColors.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButton() {
    return FloatingActionButton.extended(
      onPressed: () => _askAIAboutDocument(),
      icon: const Icon(Icons.smart_toy),
      label: const Text('Hỏi AI về VB này'),
      backgroundColor: AppColors.secondary,
    );
  }

  // Helper methods
  Color _getTypeColor() {
    return AppColors.documentTypeColors[_document!.type] ?? AppColors.primary;
  }

  String _getCategoryName(String categoryId) {
    // In a real app, you would look this up from the categories list
    return categoryId; // Placeholder
  }

  // Event handlers
  void _handleMenuAction(String action) {
    switch (action) {
      case 'copy_link':
        _copyLink();
        break;
      case 'copy_title':
        _copyTitle();
        break;
      case 'share':
        _shareDocument();
        break;
    }
  }

  void _copyLink() {
    final link =
        _document!.url ?? 'https://example.com/documents/${_document!.id}';
    Clipboard.setData(ClipboardData(text: link));
    Fluttertoast.showToast(
      msg: 'Đã sao chép liên kết',
      backgroundColor: AppColors.success,
    );
  }

  void _copyTitle() {
    Clipboard.setData(ClipboardData(text: _document!.fullTitle));
    Fluttertoast.showToast(
      msg: 'Đã sao chép tiêu đề',
      backgroundColor: AppColors.success,
    );
  }

  void _copyContent() {
    if (_document!.content != null) {
      Clipboard.setData(ClipboardData(text: _document!.content!));
      Fluttertoast.showToast(
        msg: 'Đã sao chép nội dung',
        backgroundColor: AppColors.success,
      );
    }
  }

  void _shareDocument() {
    // TODO: Implement native sharing
    Fluttertoast.showToast(
      msg: 'Tính năng chia sẻ sẽ được bổ sung',
      backgroundColor: AppColors.info,
    );
  }

  void _searchRelated(String type) {
    if (type == 'category' && _document!.category != null) {
      context.goToDocuments(category: _document!.category!);
    } else if (type == 'type') {
      context.goToDocuments(query: _document!.type);
    }
  }

  void _askAIAboutDocument() {
    final query = 'Hãy giải thích về ${_document!.title}';
    context.goToChat();

    // TODO: Pre-fill chat with document question
    Fluttertoast.showToast(
      msg: 'Đang chuyển đến chat AI...',
      backgroundColor: AppColors.info,
    );
  }
}
