// lib/services/documents_service.dart
import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../models/document_model.dart';
import '../core/constants/app_constants.dart';

class DocumentsService {
  final Logger _logger = Logger();
  final http.Client _httpClient = http.Client();

  /// Lấy danh sách categories
  Future<List<DocumentCategoryModel>> getCategories() async {
    try {
      // TODO: Thay bằng API call thật
      // final response = await _httpClient.get(Uri.parse('${AppConstants.documentsApiUrl}/categories'));

      // Mock data từ constants
      await Future.delayed(const Duration(milliseconds: 500));

      return AppConstants.documentCategories
          .map((cat) => DocumentCategoryModel.fromJson(cat))
          .toList();
    } catch (e) {
      _logger.e('Error getting categories: $e');
      rethrow;
    }
  }

  /// Tìm kiếm văn bản
  Future<SearchResultModel> searchDocuments({
    required String query,
    SearchFiltersModel? filters,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      // TODO: Thay bằng API call thật
      // final response = await _callSearchAPI(query, filters, page, limit);

      // Mock implementation
      return await _mockSearchDocuments(query, filters, page, limit);
    } catch (e) {
      _logger.e('Error searching documents: $e');
      rethrow;
    }
  }

  /// Lấy văn bản theo category
  Future<SearchResultModel> getDocumentsByCategory(String categoryId) async {
    try {
      // TODO: API call thật
      await Future.delayed(const Duration(milliseconds: 800));

      return await _mockDocumentsByCategory(categoryId);
    } catch (e) {
      _logger.e('Error getting documents by category: $e');
      rethrow;
    }
  }

  /// Lấy văn bản mới nhất
  Future<SearchResultModel> getLatestDocuments({int limit = 20}) async {
    try {
      // TODO: API call thật
      await Future.delayed(const Duration(milliseconds: 600));

      return await _mockLatestDocuments(limit);
    } catch (e) {
      _logger.e('Error getting latest documents: $e');
      rethrow;
    }
  }

  /// Lấy chi tiết văn bản
  Future<LegalDocumentModel> getDocumentDetail(String documentId) async {
    try {
      // TODO: API call thật
      await Future.delayed(const Duration(milliseconds: 400));

      return _mockDocumentDetail(documentId);
    } catch (e) {
      _logger.e('Error getting document detail: $e');
      rethrow;
    }
  }

  // Mock implementations (cho demo)

  Future<SearchResultModel> _mockSearchDocuments(
    String query,
    SearchFiltersModel? filters,
    int page,
    int limit,
  ) async {
    final random = Random();
    final startTime = DateTime.now();

    // Simulate search delay based on query complexity
    final delay = 500 + random.nextInt(1000);
    await Future.delayed(Duration(milliseconds: delay));

    // Generate mock results based on query
    final documents = _generateMockDocuments(query, filters, page, limit);
    final total = _calculateMockTotal(query, filters);
    final totalPages = (total / limit).ceil();

    final endTime = DateTime.now();
    final searchTime = endTime.difference(startTime).inMilliseconds / 1000.0;

    return SearchResultModel(
      documents: documents,
      total: total,
      currentPage: page,
      totalPages: totalPages,
      query: query,
      filters: filters,
      searchTime: searchTime,
    );
  }

  List<LegalDocumentModel> _generateMockDocuments(
    String query,
    SearchFiltersModel? filters,
    int page,
    int limit,
  ) {
    final documents = <LegalDocumentModel>[];
    final random = Random(query.hashCode + page);

    // Generate documents based on query keywords
    final lowerQuery = query.toLowerCase();

    if (lowerQuery.contains('lao động') || lowerQuery.contains('lao dong')) {
      documents.addAll(_getLaborLawDocuments(random, limit ~/ 3));
    }

    if (lowerQuery.contains('dân sự') || lowerQuery.contains('dan su')) {
      documents.addAll(_getCivilLawDocuments(random, limit ~/ 3));
    }

    if (lowerQuery.contains('doanh nghiệp') ||
        lowerQuery.contains('kinh doanh')) {
      documents.addAll(_getBusinessLawDocuments(random, limit ~/ 3));
    }

    if (lowerQuery.contains('thuế') || lowerQuery.contains('thue')) {
      documents.addAll(_getTaxLawDocuments(random, limit ~/ 3));
    }

    // Fill remaining slots with general documents
    while (documents.length < limit) {
      documents.add(_generateRandomDocument(random, documents.length + 1));
    }

    return documents.take(limit).toList();
  }

  List<LegalDocumentModel> _getLaborLawDocuments(Random random, int count) {
    final docs = [
      LegalDocumentModel(
        id: 'labor_001',
        title: 'Luật Lao động',
        type: 'Luật',
        number: '45/2019/QH14',
        publishDate: '2019-11-20',
        effectiveDate: '2021-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'labor',
        summary:
            'Quy định về quyền và nghĩa vụ của người lao động và người sử dụng lao động',
        relevanceScore: 0.95,
      ),
      LegalDocumentModel(
        id: 'labor_002',
        title: 'Nghị định về bảo hiểm xã hội',
        type: 'Nghị định',
        number: '146/2018/NĐ-CP',
        publishDate: '2018-10-17',
        effectiveDate: '2019-01-01',
        status: 'active',
        agency: 'Chính phủ',
        category: 'labor',
        summary: 'Hướng dẫn chi tiết về chế độ bảo hiểm xã hội',
        relevanceScore: 0.88,
      ),
      LegalDocumentModel(
        id: 'labor_003',
        title: 'Thông tư hướng dẫn thời gian làm việc',
        type: 'Thông tư',
        number: '10/2020/TT-BLĐTBXH',
        publishDate: '2020-06-15',
        effectiveDate: '2020-08-01',
        status: 'active',
        agency: 'Bộ Lao động - Thương binh và Xã hội',
        category: 'labor',
        summary:
            'Quy định cụ thể về giờ làm việc, nghỉ ngơi của người lao động',
        relevanceScore: 0.82,
      ),
    ];

    return docs.take(count).toList();
  }

  List<LegalDocumentModel> _getCivilLawDocuments(Random random, int count) {
    final docs = [
      LegalDocumentModel(
        id: 'civil_001',
        title: 'Bộ luật Dân sự',
        type: 'Luật',
        number: '91/2015/QH13',
        publishDate: '2015-11-24',
        effectiveDate: '2017-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'civil',
        summary:
            'Quy định về quan hệ dân sự, quyền và nghĩa vụ của cá nhân, tổ chức',
        relevanceScore: 0.92,
      ),
      LegalDocumentModel(
        id: 'civil_002',
        title: 'Luật Hôn nhân và Gia đình',
        type: 'Luật',
        number: '52/2014/QH13',
        publishDate: '2014-06-19',
        effectiveDate: '2017-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'civil',
        summary:
            'Quy định về hôn nhân, quan hệ gia đình, quyền và nghĩa vụ của các thành viên',
        relevanceScore: 0.85,
      ),
    ];

    return docs.take(count).toList();
  }

  List<LegalDocumentModel> _getBusinessLawDocuments(Random random, int count) {
    final docs = [
      LegalDocumentModel(
        id: 'business_001',
        title: 'Luật Doanh nghiệp',
        type: 'Luật',
        number: '59/2020/QH14',
        publishDate: '2020-06-17',
        effectiveDate: '2021-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'business',
        summary: 'Quy định về thành lập, tổ chức và hoạt động của doanh nghiệp',
        relevanceScore: 0.90,
      ),
      LegalDocumentModel(
        id: 'business_002',
        title: 'Luật Đầu tư',
        type: 'Luật',
        number: '61/2020/QH14',
        publishDate: '2020-06-17',
        effectiveDate: '2021-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'business',
        summary: 'Quy định về hoạt động đầu tư kinh doanh tại Việt Nam',
        relevanceScore: 0.87,
      ),
    ];

    return docs.take(count).toList();
  }

  List<LegalDocumentModel> _getTaxLawDocuments(Random random, int count) {
    final docs = [
      LegalDocumentModel(
        id: 'tax_001',
        title: 'Luật Thuế thu nhập cá nhân',
        type: 'Luật',
        number: '04/2007/QH12',
        publishDate: '2007-11-21',
        effectiveDate: '2009-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'tax',
        summary:
            'Quy định về thuế thu nhập cá nhân của người có thu nhập tại Việt Nam',
        relevanceScore: 0.89,
      ),
      LegalDocumentModel(
        id: 'tax_002',
        title: 'Luật Thuế giá trị gia tăng',
        type: 'Luật',
        number: '13/2008/QH12',
        publishDate: '2008-06-03',
        effectiveDate: '2009-01-01',
        status: 'active',
        agency: 'Quốc hội',
        category: 'tax',
        summary:
            'Quy định về thuế giá trị gia tăng đối với hoạt động sản xuất kinh doanh',
        relevanceScore: 0.86,
      ),
    ];

    return docs.take(count).toList();
  }

  LegalDocumentModel _generateRandomDocument(Random random, int index) {
    final types = AppConstants.documentTypes;
    final agencies = [
      'Quốc hội',
      'Chính phủ',
      'Bộ Tư pháp',
      'Bộ Tài chính',
      'Bộ Công an'
    ];
    final categories = AppConstants.documentCategories;

    final type = types[random.nextInt(types.length)];
    final agency = agencies[random.nextInt(agencies.length)];
    final category = categories[random.nextInt(categories.length)];

    final year = 2015 + random.nextInt(10);
    final month = 1 + random.nextInt(12);
    final day = 1 + random.nextInt(28);

    return LegalDocumentModel(
      id: 'doc_${index.toString().padLeft(3, '0')}',
      title: _generateDocumentTitle(type, index),
      type: type,
      number: '${10 + random.nextInt(90)}/$year/${_getAgencyCode(agency)}',
      publishDate:
          '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}',
      effectiveDate: '$year-${(month + 1).toString().padLeft(2, '0')}-01',
      status: random.nextBool() ? 'active' : 'expired',
      agency: agency,
      category: category['id'],
      summary: 'Tóm tắt nội dung văn bản pháp luật số ${index}',
      relevanceScore: 0.5 + random.nextDouble() * 0.4,
    );
  }

  String _generateDocumentTitle(String type, int index) {
    switch (type.toLowerCase()) {
      case 'luật':
        return 'Luật số $index về quy định pháp lý';
      case 'nghị định':
        return 'Nghị định số $index quy định chi tiết';
      case 'thông tư':
        return 'Thông tư số $index hướng dẫn thực hiện';
      case 'quyết định':
        return 'Quyết định số $index về việc ban hành';
      case 'nghị quyết':
        return 'Nghị quyết số $index về chủ trương';
      default:
        return 'Văn bản số $index';
    }
  }

  String _getAgencyCode(String agency) {
    switch (agency) {
      case 'Quốc hội':
        return 'QH15';
      case 'Chính phủ':
        return 'NĐ-CP';
      case 'Bộ Tư pháp':
        return 'TT-BTP';
      case 'Bộ Tài chính':
        return 'TT-BTC';
      case 'Bộ Công an':
        return 'TT-BCA';
      default:
        return 'TT-BXX';
    }
  }

  int _calculateMockTotal(String query, SearchFiltersModel? filters) {
    final random = Random(query.hashCode);
    final baseTotal = 100 + random.nextInt(5000);

    // Adjust based on filters
    double multiplier = 1.0;
    if (filters?.hasActiveFilters == true) {
      multiplier = 0.3 + random.nextDouble() * 0.4; // 30-70% of base
    }

    return (baseTotal * multiplier).round();
  }

  Future<SearchResultModel> _mockDocumentsByCategory(String categoryId) async {
    final random = Random(categoryId.hashCode);
    final documents = <LegalDocumentModel>[];

    // Generate category-specific documents
    for (int i = 1; i <= 15; i++) {
      documents.add(_generateCategoryDocument(categoryId, i, random));
    }

    return SearchResultModel(
      documents: documents,
      total: documents.length,
      currentPage: 1,
      totalPages: 1,
      searchTime: 0.5 + random.nextDouble() * 0.5,
    );
  }

  LegalDocumentModel _generateCategoryDocument(
      String categoryId, int index, Random random) {
    final categoryInfo = AppConstants.documentCategories.firstWhere(
        (cat) => cat['id'] == categoryId,
        orElse: () => AppConstants.documentCategories.first);

    return LegalDocumentModel(
      id: '${categoryId}_$index',
      title: '${categoryInfo['name']} - Văn bản $index',
      type: AppConstants
          .documentTypes[random.nextInt(AppConstants.documentTypes.length)],
      number: '${10 + random.nextInt(90)}/2024/XX',
      publishDate:
          '2024-${(1 + random.nextInt(12)).toString().padLeft(2, '0')}-01',
      effectiveDate:
          '2024-${(2 + random.nextInt(11)).toString().padLeft(2, '0')}-01',
      status: 'active',
      agency: 'Cơ quan ban hành',
      category: categoryId,
      summary: 'Văn bản thuộc lĩnh vực ${categoryInfo['name']}',
      relevanceScore: 0.7 + random.nextDouble() * 0.3,
    );
  }

  Future<SearchResultModel> _mockLatestDocuments(int limit) async {
    final random = Random();
    final documents = <LegalDocumentModel>[];
    final now = DateTime.now();

    for (int i = 1; i <= limit; i++) {
      final daysAgo = random.nextInt(30);
      final publishDate = now.subtract(Duration(days: daysAgo));

      documents.add(LegalDocumentModel(
        id: 'latest_$i',
        title: 'Văn bản mới nhất số $i',
        type: AppConstants
            .documentTypes[random.nextInt(AppConstants.documentTypes.length)],
        number: '${i}/2024/XX',
        publishDate:
            '${publishDate.year}-${publishDate.month.toString().padLeft(2, '0')}-${publishDate.day.toString().padLeft(2, '0')}',
        effectiveDate:
            '2024-${(publishDate.month + 1).toString().padLeft(2, '0')}-01',
        status: 'active',
        agency: 'Cơ quan ban hành',
        category: AppConstants.documentCategories[
            random.nextInt(AppConstants.documentCategories.length)]['id'],
        summary: 'Văn bản được ban hành gần đây',
        relevanceScore: 1.0 - (i * 0.02), // Giảm dần theo thời gian
      ));
    }

    return SearchResultModel(
      documents: documents,
      total: documents.length,
      currentPage: 1,
      totalPages: 1,
      searchTime: 0.3 + random.nextDouble() * 0.3,
    );
  }

  LegalDocumentModel _mockDocumentDetail(String documentId) {
    final random = Random(documentId.hashCode);

    return LegalDocumentModel(
      id: documentId,
      title: 'Chi tiết văn bản $documentId',
      type: AppConstants
          .documentTypes[random.nextInt(AppConstants.documentTypes.length)],
      number: '${10 + random.nextInt(90)}/2024/XX',
      publishDate: '2024-01-15',
      effectiveDate: '2024-02-01',
      status: 'active',
      agency: 'Cơ quan ban hành',
      category: 'business',
      content: _generateMockContent(documentId),
      summary: 'Tóm tắt chi tiết của văn bản $documentId',
      url: 'https://example.com/documents/$documentId',
      tags: ['tag1', 'tag2', 'tag3'],
      relevanceScore: 0.95,
    );
  }

  String _generateMockContent(String documentId) {
    return '''
VĂN BAN PHÁP LUẬT MẪU
ID: $documentId

Chương I: QUY ĐỊNH CHUNG

Điều 1. Phạm vi điều chỉnh
Văn bản này quy định về...

Điều 2. Đối tượng áp dụng
1. Cá nhân, tổ chức...
2. Doanh nghiệp, hợp tác xã...

Chương II: CÁC QUY ĐỊNH CHI TIẾT

Điều 3. Quyền và nghĩa vụ
1. Các quyền được quy định...
2. Các nghĩa vụ phải thực hiện...

Điều 4. Trách nhiệm thực hiện
Các cơ quan, tổ chức có trách nhiệm...

Chương III: ĐIỀU KHOẢN THI HÀNH

Điều 5. Hiệu lực thi hành
Văn bản này có hiệu lực kể từ ngày...

Điều 6. Trách nhiệm thi hành
Các Bộ, ngành, UBND các cấp có trách nhiệm thi hành...
''';
  }

  // TODO: Real API implementation
  Future<http.Response> _callSearchAPI(
    String query,
    SearchFiltersModel? filters,
    int page,
    int limit,
  ) async {
    final uri = Uri.parse('${AppConstants.documentsApiUrl}/search').replace(
      queryParameters: {
        'q': query,
        'page': page.toString(),
        'limit': limit.toString(),
        if (filters?.category != null) 'category': filters!.category!,
        if (filters?.type != null) 'type': filters!.type!,
        if (filters?.status != null) 'status': filters!.status!,
        if (filters?.agency != null) 'agency': filters!.agency!,
        if (filters?.dateFrom != null)
          'dateFrom': filters!.dateFrom!.toIso8601String(),
        if (filters?.dateTo != null)
          'dateTo': filters!.dateTo!.toIso8601String(),
      },
    );

    return await _httpClient.get(uri);
  }

  void dispose() {
    _httpClient.close();
  }
}
