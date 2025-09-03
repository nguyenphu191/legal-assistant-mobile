// lib/screens/documents/documents_screen.dart
import 'package:flutter/material.dart';
import 'package:legal_assistant_mobile/widgets/documents/search_bar.dart';
import 'package:provider/provider.dart';

import '../../providers/documents_provider.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../widgets/common/custom_text_field.dart';
import '../../widgets/common/loading_widget.dart';
import '../../widgets/documents/document_card.dart';

class DocumentsScreen extends StatefulWidget {
  final String? initialQuery;
  final String? initialCategory;

  const DocumentsScreen({
    super.key,
    this.initialQuery,
    this.initialCategory,
  });

  @override
  State<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends State<DocumentsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _showSearchSuggestions = false;

  @override
  void initState() {
    super.initState();
    _initializeScreen();
    _setupScrollListener();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _initializeScreen() {
    final documentsProvider = context.read<DocumentsProvider>();

    // Load categories if not loaded
    documentsProvider.loadCategories();

    // Handle initial parameters
    if (widget.initialQuery != null) {
      _searchController.text = widget.initialQuery!;
      documentsProvider.searchDocuments(widget.initialQuery!);
    } else if (widget.initialCategory != null) {
      documentsProvider.getDocumentsByCategory(widget.initialCategory!);
    } else {
      documentsProvider.getLatestDocuments();
    }
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        // Load more when near bottom
        _loadMoreDocuments();
      }
    });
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
            child: Consumer<DocumentsProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading && !provider.hasSearched) {
                  return const LoadingWidget(
                    message: 'Đang tải văn bản...',
                  );
                }

                if (provider.hasSearched && provider.documents.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildDocumentsList(provider);
              },
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Văn bản Pháp luật'),
      actions: [
        // Filter button
        Consumer<DocumentsProvider>(
          builder: (context, provider, child) {
            return IconButton(
              icon: Icon(
                Icons.filter_list,
                color: provider.hasActiveFilters
                    ? AppColors.primary
                    : AppColors.onSurface,
              ),
              onPressed: () => _showFilters(),
            );
          },
        ),

        // Menu button
        PopupMenuButton<String>(
          onSelected: _handleMenuAction,
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'latest',
              child: Row(
                children: [
                  Icon(Icons.new_releases_outlined),
                  SizedBox(width: 12),
                  Text('Văn bản mới nhất'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'categories',
              child: Row(
                children: [
                  Icon(Icons.category_outlined),
                  SizedBox(width: 12),
                  Text('Danh mục'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'help',
              child: Row(
                children: [
                  Icon(Icons.help_outline),
                  SizedBox(width: 12),
                  Text('Hướng dẫn tìm kiếm'),
                ],
              ),
            ),
          ],
        ),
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
      child: Column(
        children: [
          // Search bar
          SearchTextField(
            controller: _searchController,
            hint: 'Tìm kiếm văn bản pháp luật...',
            onChanged: _onSearchChanged,
            onSubmitted: _performSearch,
            autoFocus: widget.initialQuery == null,
          ),

          // Search suggestions
          if (_showSearchSuggestions) _buildSearchSuggestions(),

          // Active filters
          Consumer<DocumentsProvider>(
            builder: (context, provider, child) {
              if (!provider.hasActiveFilters) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.only(top: 12),
                child: _buildActiveFilters(provider),
              );
            },
          ),

          // Search results summary
          Consumer<DocumentsProvider>(
            builder: (context, provider, child) {
              if (!provider.hasSearched) return const SizedBox.shrink();

              return Container(
                margin: const EdgeInsets.only(top: 8),
                child: _buildResultsSummary(provider),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSuggestions() {
    return Container(
      margin: const EdgeInsets.only(top: 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: context
            .read<DocumentsProvider>()
            .getSuggestedSearches()
            .map((suggestion) => _buildSuggestionChip(suggestion))
            .toList(),
      ),
    );
  }

  Widget _buildSuggestionChip(String suggestion) {
    return GestureDetector(
      onTap: () => _selectSuggestion(suggestion),
      child: Chip(
        label: Text(suggestion),
        backgroundColor: AppColors.primaryContainer.withOpacity(0.3),
        side: BorderSide.none,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        labelStyle: const TextStyle(fontSize: 12),
      ),
    );
  }

  Widget _buildActiveFilters(DocumentsProvider provider) {
    final filters = provider.filters;
    final activeFilters = <Widget>[];

    if (filters.category != null) {
      activeFilters
          .add(_buildFilterChip('Danh mục', filters.category!, 'category'));
    }

    if (filters.type != null) {
      activeFilters.add(_buildFilterChip('Loại VB', filters.type!, 'type'));
    }

    if (filters.status != null) {
      activeFilters
          .add(_buildFilterChip('Trạng thái', filters.status!, 'status'));
    }

    if (filters.agency != null) {
      activeFilters.add(_buildFilterChip('Cơ quan', filters.agency!, 'agency'));
    }

    if (activeFilters.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Bộ lọc đang áp dụng:',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.onSurfaceVariant,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () => provider.clearAllFilters(),
              child: const Text(
                'Xóa tất cả',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: activeFilters,
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, String value, String filterType) {
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: AppColors.primary.withOpacity(0.1),
      deleteIcon: const Icon(Icons.close, size: 16),
      onDeleted: () {
        context.read<DocumentsProvider>().clearFilter(filterType);
      },
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelStyle: const TextStyle(fontSize: 12),
    );
  }

  Widget _buildResultsSummary(DocumentsProvider provider) {
    final result = provider.searchResult;
    if (result == null) return const SizedBox.shrink();

    return Row(
      children: [
        Expanded(
          child: Text(
            '${result.resultsText} ${result.searchTimeText}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        if (provider.currentQuery.isNotEmpty)
          TextButton(
            onPressed: () => _clearSearch(),
            child: const Text(
              'Xóa tìm kiếm',
              style: TextStyle(fontSize: 12),
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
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
              'Thử tìm kiếm với từ khóa khác hoặc điều chỉnh bộ lọc',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => _showSearchHelp(),
              child: const Text('Hướng dẫn tìm kiếm'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDocumentsList(DocumentsProvider provider) {
    return RefreshIndicator(
      onRefresh: _refreshDocuments,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(16),
        itemCount: provider.documents.length + (provider.hasMorePages ? 1 : 0),
        itemBuilder: (context, index) {
          if (index >= provider.documents.length) {
            return _buildLoadMoreIndicator(provider);
          }

          final document = provider.documents[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: DocumentCard(
              document: document,
              onTap: () => context.goToDocumentDetail(document.id),
              showRelevanceScore: provider.currentQuery.isNotEmpty,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadMoreIndicator(DocumentsProvider provider) {
    if (provider.isSearching) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return const SizedBox.shrink();
  }

  // Event handlers
  void _onSearchChanged(String value) {
    setState(() {
      _showSearchSuggestions = value.isEmpty;
    });
  }

  void _performSearch(String query) {
    if (query.trim().isNotEmpty) {
      final provider = context.read<DocumentsProvider>();
      provider.searchDocuments(query.trim());
      provider.addToSearchHistory(query.trim());

      setState(() {
        _showSearchSuggestions = false;
      });
    }
  }

  void _selectSuggestion(String suggestion) {
    _searchController.text = suggestion;
    _performSearch(suggestion);
  }

  void _clearSearch() {
    _searchController.clear();
    context.read<DocumentsProvider>().clearAll();
    setState(() {
      _showSearchSuggestions = false;
    });
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  void _handleMenuAction(String action) {
    final provider = context.read<DocumentsProvider>();

    switch (action) {
      case 'latest':
        _searchController.clear();
        provider.getLatestDocuments();
        break;

      case 'categories':
        _showCategoriesBottomSheet();
        break;

      case 'help':
        _showSearchHelp();
        break;
    }
  }

  void _showCategoriesBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer<DocumentsProvider>(
        builder: (context, provider, child) {
          return Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Danh mục văn bản',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 16),
                ...provider.categories.map(
                  (category) => ListTile(
                    title: Text(category.name),
                    subtitle: Text('${category.formattedCount} văn bản'),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () {
                      Navigator.pop(context);
                      provider.getDocumentsByCategory(category.id);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSearchHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hướng dẫn tìm kiếm'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('• Nhập từ khóa liên quan đến nội dung cần tìm'),
              Text('• Sử dụng tên luật, nghị định cụ thể'),
              Text('• Tìm theo số hiệu văn bản (VD: "45/2019")'),
              Text('• Tìm theo cơ quan ban hành'),
              Text('• Sử dụng bộ lọc để thu hẹp kết quả'),
              Text('• Kết hợp nhiều từ khóa để tìm chính xác hơn'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  Future<void> _refreshDocuments() async {
    final provider = context.read<DocumentsProvider>();

    if (provider.currentQuery.isNotEmpty) {
      await provider.searchDocuments(provider.currentQuery);
    } else {
      await provider.getLatestDocuments();
    }
  }

  void _loadMoreDocuments() {
    final provider = context.read<DocumentsProvider>();
    if (provider.hasMorePages && !provider.isSearching) {
      provider.loadMoreDocuments();
    }
  }
}
