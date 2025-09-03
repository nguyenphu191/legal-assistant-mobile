// lib/services/chat_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../models/message_model.dart';
import '../core/constants/app_constants.dart';

class ChatService {
  final Logger _logger = Logger();
  final http.Client _httpClient = http.Client();

  // Danh sách phản hồi mẫu cho demo (sau này sẽ thay bằng API thật)
  final List<String> _mockResponses = [
    'Tôi có thể giúp bạn tra cứu thông tin pháp luật này. Để cung cấp câu trả lời chính xác nhất, bạn có thể cho tôi biết thêm chi tiết về vấn đề cụ thể không?',
    'Dựa trên câu hỏi của bạn, tôi sẽ tham khảo các văn bản pháp luật liên quan và đưa ra phản hồi phù hợp.',
    'Đây là một câu hỏi hay về pháp luật. Tôi sẽ phân tích và cung cấp thông tin chi tiết từ cơ sở dữ liệu pháp luật Việt Nam.',
    'Cảm ơn bạn đã sử dụng AI Tra cứu Luật. Tôi sẽ hỗ trợ bạn tìm hiểu về vấn đề này một cách tốt nhất.',
    'Theo quy định pháp luật hiện hành, tôi sẽ cung cấp thông tin chính xác và cập nhật nhất cho bạn.',
    'Vấn đề bạn đề cập liên quan đến nhiều khía cạnh pháp lý. Hãy để tôi phân tích chi tiết cho bạn.',
    'Dựa trên kinh nghiệm tra cứu pháp luật, tôi khuyên bạn nên xem xét các điểm sau:',
  ];

  /// Lấy phản hồi từ AI (hiện tại dùng mock, sau này tích hợp API thật)
  Future<String> getAIResponse(
    String userMessage,
    List<MessageModel> conversationHistory,
  ) async {
    try {
      // TODO: Thay thế bằng API call thật
      // Ví dụ gọi API:
      // final response = await _callOpenAIAPI(userMessage, conversationHistory);
      // return response;

      // Hiện tại dùng mock response với logic thông minh hơn
      return await _getMockResponse(userMessage, conversationHistory);
    } catch (e) {
      _logger.e('Error getting AI response: $e');
      return 'Xin lỗi, tôi đang gặp sự cố kỹ thuật. Vui lòng thử lại sau.';
    }
  }

  /// Mock response với logic thông minh (dành cho demo)
  Future<String> _getMockResponse(
    String userMessage,
    List<MessageModel> conversationHistory,
  ) async {
    // Simulate network delay
    await Future.delayed(
        Duration(milliseconds: 1000 + (500 * (1 + (userMessage.length % 3)))));

    final lowerMessage = userMessage.toLowerCase();

    // Phản hồi theo từ khóa
    if (lowerMessage.contains('luật lao động') ||
        lowerMessage.contains('lao động')) {
      return _getLaborLawResponse(userMessage);
    } else if (lowerMessage.contains('hợp đồng')) {
      return _getContractResponse(userMessage);
    } else if (lowerMessage.contains('doanh nghiệp') ||
        lowerMessage.contains('kinh doanh')) {
      return _getBusinessLawResponse(userMessage);
    } else if (lowerMessage.contains('thuế')) {
      return _getTaxLawResponse(userMessage);
    } else if (lowerMessage.contains('hình sự') ||
        lowerMessage.contains('tội phạm')) {
      return _getCriminalLawResponse(userMessage);
    } else if (lowerMessage.contains('dân sự') ||
        lowerMessage.contains('tranh chấp')) {
      return _getCivilLawResponse(userMessage);
    } else if (lowerMessage.contains('thủ tục')) {
      return _getProcedureResponse(userMessage);
    } else if (_isGreeting(lowerMessage)) {
      return _getGreetingResponse();
    } else if (_isThankYou(lowerMessage)) {
      return _getThankYouResponse();
    } else {
      // Phản hồi chung với context của cuộc trò chuyện
      return _getGeneralResponse(userMessage, conversationHistory);
    }
  }

  String _getLaborLawResponse(String message) {
    final responses = [
      'Về Luật Lao động, tôi có thể giúp bạn tra cứu các quy định về:\n\n• Hợp đồng lao động\n• Thời gian làm việc và nghỉ ngơi\n• Tiền lương và phúc lợi\n• Bảo hiểm xã hội\n• Quyền và nghĩa vụ của người lao động\n\nBạn muốn tìm hiểu điều gì cụ thể?',
      'Luật Lao động số 45/2019/QH14 có hiệu lực từ 01/01/2021 quy định chi tiết về quyền và nghĩa vụ của người lao động và người sử dụng lao động. Bạn có câu hỏi cụ thể nào về luật này không?',
      'Tôi có thể hỗ trợ bạn về các vấn đề lao động như: thời gian thử việc, chế độ nghỉ phép, trợ cấp thôi việc, giải quyết tranh chấp lao động. Vấn đề nào bạn quan tâm?',
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  String _getContractResponse(String message) {
    final responses = [
      'Về hợp đồng, tôi có thể hỗ trợ bạn:\n\n• Hướng dẫn soạn thảo các loại hợp đồng\n• Kiểm tra tính pháp lý của hợp đồng\n• Giải thích các điều khoản phức tạp\n• Xử lý tranh chấp hợp đồng\n\nBạn cần hỗ trợ loại hợp đồng nào?',
      'Hợp đồng cần phải có các yếu tố: chủ thể, nội dung, hình thức để có hiệu lực pháp lý. Bạn muốn tôi hướng dẫn soạn hợp đồng gì cụ thể?',
      'Tôi có thể giúp bạn với nhiều loại hợp đồng: mua bán, cho thuê, lao động, dịch vụ, đối tác... Bạn đang quan tâm đến loại hợp đồng nào?',
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  String _getBusinessLawResponse(String message) {
    return 'Về pháp luật doanh nghiệp, tôi có thể hỗ trợ:\n\n• Thủ tục thành lập doanh nghiệp\n• Quyền và nghĩa vụ của doanh nghiệp\n• Luật Doanh nghiệp 2020\n• Giấy phép kinh doanh\n• Quản trị công ty\n• Giải thể doanh nghiệp\n\nBạn cần tư vấn về vấn đề gì?';
  }

  String _getTaxLawResponse(String message) {
    return 'Về pháp luật thuế, tôi có thể giúp bạn:\n\n• Thuế thu nhập cá nhân\n• Thuế thu nhập doanh nghiệp\n• Thuế giá trị gia tăng (VAT)\n• Thuế nhà đất\n• Thủ tục khai thuế\n• Ưu đãi thuế\n\nBạn cần tra cứu loại thuế nào?';
  }

  String _getCriminalLawResponse(String message) {
    return 'Về pháp luật hình sự, tôi có thể cung cấp thông tin về:\n\n• Bộ luật Hình sự 2017\n• Các tội danh và hình phạt\n• Thủ tục tố tụng hình sự\n• Quyền của bị can, bị cáo\n• Điều kiện miễn trách nhiệm\n\nBạn cần tìm hiểu về tội danh nào cụ thể?';
  }

  String _getCivilLawResponse(String message) {
    return 'Về pháp luật dân sự, tôi có thể hỗ trợ:\n\n• Bộ luật Dân sự 2015\n• Quyền sở hữu tài sản\n• Nghĩa vụ dân sự\n• Hôn nhân gia đình\n• Thừa kế\n• Bồi thường thiệt hại\n\nVấn đề dân sự nào bạn quan tâm?';
  }

  String _getProcedureResponse(String message) {
    return 'Tôi có thể hướng dẫn các thủ tục:\n\n• Thủ tục hành chính\n• Đăng ký kinh doanh\n• Cấp giấy phép\n• Công chứng, chứng thực\n• Đăng ký kết hôn\n• Thủ tục tòa án\n\nBạn cần hướng dẫn thủ tục gì?';
  }

  String _getGeneralResponse(String message, List<MessageModel> history) {
    // Phân tích context cuộc trò chuyện để đưa ra phản hồi phù hợp hơn
    if (history.isNotEmpty) {
      final lastMessages = history.reversed.take(3).toList();
      final context = lastMessages.map((m) => m.content).join(' ');

      if (context.contains('luật') || context.contains('quy định')) {
        return 'Tôi đã ghi nhận câu hỏi của bạn về vấn đề pháp lý này. Để đưa ra lời khuyên chính xác nhất, bạn có thể cung cấp thêm chi tiết về tình huống cụ thể không?';
      }
    }

    return _mockResponses[DateTime.now().millisecond % _mockResponses.length];
  }

  String _getGreetingResponse() {
    final greetings = [
      'Xin chào! Tôi là AI Trợ lý Pháp luật, sẵn sàng hỗ trợ bạn tra cứu thông tin pháp luật và giải đáp các thắc mắc. Bạn cần hỗ trợ gì hôm nay?',
      'Chào bạn! Tôi có thể giúp bạn về các vấn đề pháp lý như: tra cứu văn bản luật, soạn hợp đồng, tư vấn thủ tục... Bạn có câu hỏi gì?',
      'Chào bạn! Rất vui được hỗ trợ bạn. Tôi có thể giúp tra cứu hơn 350,000 văn bản pháp luật Việt Nam. Bạn đang quan tâm đến lĩnh vực pháp lý nào?',
    ];
    return greetings[DateTime.now().millisecond % greetings.length];
  }

  String _getThankYouResponse() {
    final responses = [
      'Rất vui được giúp đỡ bạn! Nếu có thêm câu hỏi nào về pháp luật, đừng ngần ngại hỏi tôi nhé.',
      'Không có gì! Tôi luôn sẵn sàng hỗ trợ bạn về các vấn đề pháp lý. Chúc bạn thành công!',
      'Cảm ơn bạn! Hy vọng thông tin tôi cung cấp hữu ích. Hãy liên hệ khi cần tư vấn thêm.',
    ];
    return responses[DateTime.now().millisecond % responses.length];
  }

  bool _isGreeting(String message) {
    final greetingWords = [
      'xin chào',
      'chào',
      'hello',
      'hi',
      'chào bạn',
      'xin chào bạn'
    ];
    return greetingWords.any((greeting) => message.contains(greeting));
  }

  bool _isThankYou(String message) {
    final thankWords = ['cảm ơn', 'thank you', 'thanks', 'cám ơn', 'tks'];
    return thankWords.any((thank) => message.contains(thank));
  }

  /// TODO: Implement real API call
  /// Ví dụ gọi API thật (OpenAI, Claude, hoặc API tự phát triển)
  Future<String> _callRealAPI(
      String userMessage, List<MessageModel> history) async {
    try {
      // Build conversation context
      final messages = <Map<String, dynamic>>[];

      // System prompt
      messages.add({
        'role': 'system',
        'content':
            '''Bạn là AI Trợ lý Pháp luật chuyên nghiệp, chuyên về pháp luật Việt Nam.
Nhiệm vụ:
- Tra cứu và giải thích văn bản pháp luật
- Tư vấn pháp lý chính xác
- Hướng dẫn thủ tục hành chính
- Hỗ trợ soạn thảo hợp đồng

Nguyên tắc:
- Chỉ cung cấp thông tin chính xác, có căn cứ pháp lý
- Trích dẫn nguồn văn bản khi có thể
- Khuyến cáo tham khảo thêm chuyên gia khi cần
- Sử dụng tiếng Việt chuyên nghiệp'''
      });

      // Add conversation history (last 5 messages for context)
      final recentHistory = history.reversed.take(5).toList().reversed;
      for (final msg in recentHistory) {
        messages.add({
          'role': msg.isUser ? 'user' : 'assistant',
          'content': msg.content,
        });
      }

      // Add current message
      messages.add({
        'role': 'user',
        'content': userMessage,
      });

      // API call (example for OpenAI)
      final response = await _httpClient.post(
        Uri.parse('https://api.openai.com/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer YOUR_API_KEY', // Thay bằng API key thật
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': messages,
          'max_tokens': 1000,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('API call failed: ${response.statusCode}');
      }
    } catch (e) {
      _logger.e('Real API call failed: $e');
      rethrow;
    }
  }

  void dispose() {
    _httpClient.close();
  }
}
