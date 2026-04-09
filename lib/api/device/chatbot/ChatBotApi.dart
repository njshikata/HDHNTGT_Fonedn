import 'package:dio/dio.dart';
import 'package:fonend_nhug/api/ApiConfig.dart';
import 'chat_request.dart';
import 'chat_response.dart';

class ChatBotApi {
  // Khởi tạo Dio với các cấu hình cơ bản
  static final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 5), // Đợi kết nối 5s
    receiveTimeout: const Duration(seconds: 3), // Đợi nhận data 3s
    responseType: ResponseType.json,
  ));

  static Future<ChatResponse> sendCommand(ChatRequest request) async {
    try {
      final String url = "${ApiConfig.baseUrl}/api/chatbot/command";

      final response = await _dio.post(
        url,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        // Dio tự động parse JSON nên không cần jsonDecode thủ công
        return ChatResponse.fromJson(response.data);
      } else {
        throw Exception("Lỗi Server: ${response.statusCode}");
      }
    } on DioException catch (e) {
      // Xử lý lỗi riêng cho Dio (mất mạng, timeout, server sập...)
      String errorMsg = "Lỗi kết nối rồi sếp!";
      if (e.type == DioExceptionType.connectionTimeout) errorMsg = "Server lâu trả lời quá sếp ạ!";

      return ChatResponse(
        botResponse: "Ối sếp ơi, $errorMsg (${e.message})",
        actionStatus: "ERROR",
        detectedIntent: "UNKNOWN",
      );
    } catch (e) {
      return ChatResponse(
        botResponse: "Lỗi không xác định: $e",
        actionStatus: "ERROR",
        detectedIntent: "UNKNOWN",
      );
    }
  }
}