// lib/models/document_model.dart

class LegalDocumentModel {
  final String id;
  final String title;
  final String type; // 'Luật', 'Nghị định', 'Thông tư', etc.
  final String? number; // Số hiệu văn bản
  final String publishDate;
  final String effectiveDate;
  final String status; // 'active', 'expired', 'draft'
  final String? agency; // Cơ quan ban hành
  final String? category; // Danh mục
  final String? content; // Nội dung chi tiết
  final String? summary; // Tóm tắt
  final String? url; // Link đến văn bản gốc
  final List<String>? tags; // Từ khóa
  final double? relevanceScore; // Điểm liên quan trong tìm kiếm

  const LegalDocumentModel({
    required this.id,
    required this.title,
    required this.type,
    this.number,
    required this.publishDate,
    required this.effectiveDate,
    required this.status,
    this.agency,
    this.category,
    this.content,
    this.summary,
    this.url,
    this.tags,
    this.relevanceScore,
  });

  factory LegalDocumentModel.fromJson(Map<String, dynamic> json) {
    return LegalDocumentModel(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      type: json['type'] ?? '',
      number: json['number'],
      publishDate: json['publishDate'] ?? '',
      effectiveDate: json['effectiveDate'] ?? '',
      status: json['status'] ?? 'active',
      agency: json['agency'],
      category: json['category'],
      content: json['content'],
      summary: json['summary'],
      url: json['url'],
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
      relevanceScore: json['relevanceScore']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'number': number,
      'publishDate': publishDate,
      'effectiveDate': effectiveDate,
      'status': status,
      'agency': agency,
      'category': category,
      'content': content,
      'summary': summary,
      'url': url,
      'tags': tags,
      'relevanceScore': relevanceScore,
    };
  }

  LegalDocumentModel copyWith({
    String? id,
    String? title,
    String? type,
    String? number,
    String? publishDate,
    String? effectiveDate,
    String? status,
    String? agency,
    String? category,
    String? content,
    String? summary,
    String? url,
    List<String>? tags,
    double? relevanceScore,
  }) {
    return LegalDocumentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      number: number ?? this.number,
      publishDate: publishDate ?? this.publishDate,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      status: status ?? this.status,
      agency: agency ?? this.agency,
      category: category ?? this.category,
      content: content ?? this.content,
      summary: summary ?? this.summary,
      url: url ?? this.url,
      tags: tags ?? this.tags,
      relevanceScore: relevanceScore ?? this.relevanceScore,
    );
  }

  // Getter methods
  bool get isActive => status == 'active';
  bool get isExpired => status == 'expired';
  bool get isDraft => status == 'draft';

  String get formattedPublishDate {
    try {
      final date = DateTime.parse(publishDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return publishDate;
    }
  }

  String get formattedEffectiveDate {
    try {
      final date = DateTime.parse(effectiveDate);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return effectiveDate;
    }
  }

  String get fullTitle {
    if (number != null && number!.isNotEmpty) {
      return '$title số $number';
    }
    return title;
  }

  String get statusText {
    switch (status) {
      case 'active':
        return 'Còn hiệu lực';
      case 'expired':
        return 'Hết hiệu lực';
      case 'draft':
        return 'Bản thảo';
      default:
        return 'Không xác định';
    }
  }

  String get typeIcon {
    switch (type.toLowerCase()) {
      case 'luật':
        return '📜';
      case 'nghị định':
        return '📋';
      case 'thông tư':
        return '📄';
      case 'quyết định':
        return '✅';
      case 'nghị quyết':
        return '📝';
      default:
        return '📄';
    }
  }

  @override
  String toString() {
    return 'LegalDocumentModel{id: $id, title: $title, type: $type, status: $status}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is LegalDocumentModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class DocumentCategoryModel {
  final String id;
  final String name;
  final String slug;
  final int count;
  final String? icon;
  final String? description;

  const DocumentCategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.count,
    this.icon,
    this.description,
  });

  factory DocumentCategoryModel.fromJson(Map<String, dynamic> json) {
    return DocumentCategoryModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
      count: json['count'] ?? 0,
      icon: json['icon'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
      'count': count,
      'icon': icon,
      'description': description,
    };
  }

  String get formattedCount {
    if (count < 1000) {
      return count.toString();
    } else if (count < 1000000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    } else {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    }
  }
}

class SearchFiltersModel {
  final String? category;
  final String? type;
  final String? status;
  final String? agency;
  final DateTime? dateFrom;
  final DateTime? dateTo;
  final List<String>? tags;

  const SearchFiltersModel({
    this.category,
    this.type,
    this.status,
    this.agency,
    this.dateFrom,
    this.dateTo,
    this.tags,
  });

  factory SearchFiltersModel.fromJson(Map<String, dynamic> json) {
    return SearchFiltersModel(
      category: json['category'],
      type: json['type'],
      status: json['status'],
      agency: json['agency'],
      dateFrom:
          json['dateFrom'] != null ? DateTime.parse(json['dateFrom']) : null,
      dateTo: json['dateTo'] != null ? DateTime.parse(json['dateTo']) : null,
      tags: json['tags'] != null ? List<String>.from(json['tags']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'type': type,
      'status': status,
      'agency': agency,
      'dateFrom': dateFrom?.toIso8601String(),
      'dateTo': dateTo?.toIso8601String(),
      'tags': tags,
    };
  }

  SearchFiltersModel copyWith({
    String? category,
    String? type,
    String? status,
    String? agency,
    DateTime? dateFrom,
    DateTime? dateTo,
    List<String>? tags,
  }) {
    return SearchFiltersModel(
      category: category ?? this.category,
      type: type ?? this.type,
      status: status ?? this.status,
      agency: agency ?? this.agency,
      dateFrom: dateFrom ?? this.dateFrom,
      dateTo: dateTo ?? this.dateTo,
      tags: tags ?? this.tags,
    );
  }

  bool get hasActiveFilters {
    return category != null ||
        type != null ||
        status != null ||
        agency != null ||
        dateFrom != null ||
        dateTo != null ||
        (tags != null && tags!.isNotEmpty);
  }

  int get activeFiltersCount {
    int count = 0;
    if (category != null) count++;
    if (type != null) count++;
    if (status != null) count++;
    if (agency != null) count++;
    if (dateFrom != null) count++;
    if (dateTo != null) count++;
    if (tags != null && tags!.isNotEmpty) count++;
    return count;
  }
}

class SearchResultModel {
  final List<LegalDocumentModel> documents;
  final int total;
  final int currentPage;
  final int totalPages;
  final String? query;
  final SearchFiltersModel? filters;
  final double? searchTime; // Thời gian tìm kiếm (giây)

  const SearchResultModel({
    required this.documents,
    required this.total,
    required this.currentPage,
    required this.totalPages,
    this.query,
    this.filters,
    this.searchTime,
  });

  factory SearchResultModel.fromJson(Map<String, dynamic> json) {
    return SearchResultModel(
      documents: (json['documents'] as List?)
              ?.map((doc) => LegalDocumentModel.fromJson(doc))
              .toList() ??
          [],
      total: json['total'] ?? 0,
      currentPage: json['currentPage'] ?? 1,
      totalPages: json['totalPages'] ?? 1,
      query: json['query'],
      filters: json['filters'] != null
          ? SearchFiltersModel.fromJson(json['filters'])
          : null,
      searchTime: json['searchTime']?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'documents': documents.map((doc) => doc.toJson()).toList(),
      'total': total,
      'currentPage': currentPage,
      'totalPages': totalPages,
      'query': query,
      'filters': filters?.toJson(),
      'searchTime': searchTime,
    };
  }

  bool get hasResults => documents.isNotEmpty;
  bool get hasMorePages => currentPage < totalPages;
  bool get hasPreviousPages => currentPage > 1;

  String get resultsText {
    if (total == 0) {
      return 'Không tìm thấy kết quả';
    } else if (total == 1) {
      return 'Tìm thấy 1 kết quả';
    } else {
      return 'Tìm thấy ${total.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} kết quả';
    }
  }

  String get searchTimeText {
    if (searchTime == null) return '';
    return 'trong ${searchTime!.toStringAsFixed(2)} giây';
  }
}
