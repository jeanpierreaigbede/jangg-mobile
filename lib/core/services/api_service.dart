import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'https://fredyhoundayi-jangg-ai-api.hf.space';
  static final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {
        'accept': 'application/json',
        'Content-Type': 'application/json',
      },
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
    ),
  );

  static Future<Map<String, dynamic>> generateCourse({
    required String topic,
    required String sector,
    required String tone,
    required String style,
    required String length,
  }) async {
    try {
      final response = await _dio.post(
        '/chat/learn',
        data: {
          'topic': topic,
          'sector': sector,
          'tone': tone,
          'style': style,
          'length': length,
        },
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        throw Exception('Failed to generate course: ${response.statusCode}');
      }
    } on DioException catch (e) {
      throw Exception('Error generating course: ${e.message}');
    } catch (e) {
      throw Exception('Error generating course: $e');
    }
  }
}


