// lib/providers/documents_provider.dart
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../models/document_model.dart';
import '../services/documents_service.dart';
import '../core/constants/app_constants.dart';

class DocumentsProvider extends ChangeNotifier {
  final DocumentsService _documentsService = DocumentsService();
  final Logger _logger = Logger();

  // State variables
  List<LegalDocumentModel> _documents = [];
  List<DocumentCategoryModel> _categories = [];
  SearchResultModel? _searchResult;
  SearchFiltersModel _filters = const SearchFiltersModel();

  bool _isLoading = false;
  bool _isSearching = false;
  bool _hasSearched = false;
  String? _errorMessage;
  String _currentQuery = '';

  // Pagination
  int _currentPage = 1;
  bool _hasMorePages = false;

  // Getters
  List<LegalDocumentModel> get documents => _documents;
  List<DocumentCategoryModel> get categories => _categories;
  SearchResultModel? get searchResult => _searchResult;
  SearchFiltersModel get filters => _filters;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  bool get hasSearched => _hasSearched;
  String? get errorMessage => _errorMessage;
  String get currentQuery => _currentQuery;
  int get currentPage => _currentPage;
  bool get hasMorePages => _hasMorePages;
  bool get hasActiveFilters => _filters.hasActiveFilters;

  /// Load categories (danh mục văn bản)
  Future<void> loadCategories() async {
    if (_categories.isNotEmpty) return; // Đã load rồi

    _setLoading(true);
    _clearError();

    try {
      _categories = await _documentsService.getCategories();
      _logger.i('Loaded ${_categories.length} document categories');
    } catch (e) {
      _logger.e('Failed to load categories: $e');
      _setError('Lỗi tải danh mục văn bản');
    } finally {
      _setLoading(false);
    }
  }

  /// Tìm kiếm văn bản
  Future<void> searchDocuments(
    String query, {
    SearchFiltersModel? filters,
    bool resetPagination = true,
  }) async {
    if (query.trim().isEmpty) {
      _clearSearch();
      return;
    }

    if (resetPagination) {
      _currentPage = 1;
    }

    _setSearching(true);
    _clearError();
    _currentQuery = query.trim();
    _filters = filters ?? const SearchFiltersModel();

    try {
      final result = await _documentsService.searchDocuments(
        query: _currentQuery,
        filters: _filters,
        page: _currentPage,
      );

      if (resetPagination) {
        _searchResult = result;
        _documents = result.documents;
      } else {
        // Load more - append to existing list
        _documents.addAll(result.documents);
        _searchResult = result.copyWith(documents: _documents);
      }

      _hasMorePages = _currentPage < result.totalPages;
      _hasSearched = true;

      _logger.i(
          'Search completed: ${result.total} results found for "$_currentQuery"');
    } catch (e) {
      _logger.e('Search failed: $e');
      _setError('Lỗi tìm kiếm văn bản');
    } finally {
      _setSearching(false);
    }
  }

  /// Load more documents (pagination)
  Future<void> loadMoreDocuments() async {
    if (!_hasMorePages || _isSearching || _currentQuery.isEmpty) {
      return;
    }

    _currentPage++;
    await searchDocuments(_currentQuery,
        filters: _filters, resetPagination: false);
  }

  /// Lấy văn bản theo category
  Future<void> getDocumentsByCategory(String categoryId) async {
    _setLoading(true);
    _clearError();
    _currentQuery = '';
    _hasSearched = true;

    try {
      final result = await _documentsService.getDocumentsByCategory(categoryId);
      _searchResult = result;
      _documents = result.documents;
      _hasMorePages = false;

      _logger.i(
          'Loaded ${result.documents.length} documents for category: $categoryId');
    } catch (e) {
      _logger.e('Failed to load documents by category: $e');
      _setError('Lỗi tải văn bản theo danh mục');
    } finally {
      _setLoading(false);
    }
  }

  /// Lấy văn bản mới nhất
  Future<void> getLatestDocuments() async {
    _setLoading(true);
    _clearError();
    _currentQuery = '';
    _hasSearched = true;

    try {
      final result = await _documentsService.getLatestDocuments();
      _searchResult = result;
      _documents = result.documents;
      _hasMorePages = false;

      _logger.i('Loaded ${result.documents.length} latest documents');
    } catch (e) {
      _logger.e('Failed to load latest documents: $e');
      _setError('Lỗi tải văn bản mới nhất');
    } finally {
      _setLoading(false);
    }
  }

  /// Lấy chi tiết văn bản
  Future<LegalDocumentModel?> getDocumentDetail(String documentId) async {
    _clearError();

    try {
      final document = await _documentsService.getDocumentDetail(documentId);
      _logger.i('Loaded document detail: $documentId');
      return document;
    } catch (e) {
      _logger.e('Failed to load document detail: $e');
      _setError('Lỗi tải chi tiết văn bản');
      return null;
    }
  }

  /// Update search filters
  void updateFilters(SearchFiltersModel newFilters) {
    _filters = newFilters;
    notifyListeners();

    // Tự động tìm kiếm lại nếu có query
    if (_currentQuery.isNotEmpty) {
      searchDocuments(_currentQuery, filters: _filters);
    }
  }

  /// Clear specific filter
  void clearFilter(String filterType) {
    switch (filterType) {
      case 'category':
        _filters = _filters.copyWith(category: null);
        break;
      case 'type':
        _filters = _filters.copyWith(type: null);
        break;
      case 'status':
        _filters = _filters.copyWith(status: null);
        break;
      case 'agency':
        _filters = _filters.copyWith(agency: null);
        break;
      case 'dateFrom':
        _filters = _filters.copyWith(dateFrom: null);
        break;
      case 'dateTo':
        _filters = _filters.copyWith(dateTo: null);
        break;
      case 'tags':
        _filters = _filters.copyWith(tags: null);
        break;
    }

    notifyListeners();

    // Re-search if there's a query
    if (_currentQuery.isNotEmpty) {
      searchDocuments(_currentQuery, filters: _filters);
    }
  }

  /// Clear all filters
  void clearAllFilters() {
    _filters = const SearchFiltersModel();
    notifyListeners();

    if (_currentQuery.isNotEmpty) {
      searchDocuments(_currentQuery);
    }
  }

  /// Clear search results
  void _clearSearch() {
    _documents.clear();
    _searchResult = null;
    _currentQuery = '';
    _hasSearched = false;
    _currentPage = 1;
    _hasMorePages = false;
    _filters = const SearchFiltersModel();
    notifyListeners();
  }

  /// Clear all data
  void clearAll() {
    _clearSearch();
    _clearError();
  }

  /// Get popular/suggested searches
  List<String> getSuggestedSearches() {
    return [
      'Luật Lao động',
      'Bộ luật Dân sự',
      'Luật Doanh nghiệp',
      'Thuế thu nhập cá nhân',
      'Bảo hiểm xã hội',
      'Hợp đồng lao động',
      'Thủ tục hành chính',
      'Luật An toàn giao thông',
      'Luật Đất đai',
      'Luật Bảo vệ môi trường',
    ];
  }

  /// Get search history (from local storage)
  List<String> getSearchHistory() {
    // TODO: Implement với SharedPreferences
    return [];
  }

  /// Add to search history
  void addToSearchHistory(String query) {
    // TODO: Implement với SharedPreferences
    _logger.i('Added to search history: $query');
  }

  /// Clear search history
  void clearSearchHistory() {
    // TODO: Implement với SharedPreferences
    _logger.i('Search history cleared');
  }

  // Helper methods
  void _setLoading(bool value) {
    if (_isLoading != value) {
      _isLoading = value;
      notifyListeners();
    }
  }

  void _setSearching(bool value) {
    if (_isSearching != value) {
      _isSearching = value;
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

  @override
  void dispose() {
    _documentsService.dispose();
    super.dispose();
  }
}

// Extension để dễ copy SearchResultModel
extension SearchResultModelExtension on SearchResultModel {
  SearchResultModel copyWith({
    List<LegalDocumentModel>? documents,
    int? total,
    int? currentPage,
    int? totalPages,
    String? query,
    SearchFiltersModel? filters,
    double? searchTime,
  }) {
    return SearchResultModel(
      documents: documents ?? this.documents,
      total: total ?? this.total,
      currentPage: currentPage ?? this.currentPage,
      totalPages: totalPages ?? this.totalPages,
      query: query ?? this.query,
      filters: filters ?? this.filters,
      searchTime: searchTime ?? this.searchTime,
    );
  }
}
