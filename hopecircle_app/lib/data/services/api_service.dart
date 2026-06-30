import 'dart:io';
import 'package:dio/dio.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String _baseUrl = 'http://10.0.2.2:8000/api'; // Android emulator
  // static const String _baseUrl = 'http://localhost:8000/api'; // iOS simulator
  // static const String _baseUrl = 'https://your-production-api.com/api';

  late final Dio _dio;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      ),
    );
    _dio.interceptors.addAll([
      PrettyDioLogger(requestBody: true, responseBody: true),
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString('auth_token');
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          handler.next(error);
        },
      ),
    ]);
  }

  Future<Map<String, dynamic>> analyzeDocuments({
    required String caseId,
    required List<String> documentUrls,
    required String caseDescription,
    required String category,
  }) async {
    final response = await _dio.post('/ai/analyze-case', data: {
      'case_id': caseId,
      'document_urls': documentUrls,
      'description': caseDescription,
      'category': category,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> generateCaseSummary({
    required String caseId,
    required String title,
    required String description,
    required String category,
    required double amountNeeded,
    required String recipientName,
  }) async {
    final response = await _dio.post('/ai/generate-summary', data: {
      'case_id': caseId,
      'title': title,
      'description': description,
      'category': category,
      'amount_needed': amountNeeded,
      'recipient_name': recipientName,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> verifyFaceMatch({
    required String profilePhotoUrl,
    required File selfieFile,
  }) async {
    final formData = FormData.fromMap({
      'profile_photo_url': profilePhotoUrl,
      'selfie': await MultipartFile.fromFile(
        selfieFile.path,
        filename: 'selfie.jpg',
      ),
    });
    final response = await _dio.post('/ai/verify-face', data: formData);
    return response.data;
  }

  Future<Map<String, dynamic>> sendConfirmationOtp({
    required String donationId,
    required String recipientPhone,
  }) async {
    final response = await _dio.post('/donations/send-otp', data: {
      'donation_id': donationId,
      'phone': recipientPhone,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String donationId,
    required String otp,
  }) async {
    final response = await _dio.post('/donations/verify-otp', data: {
      'donation_id': donationId,
      'otp': otp,
    });
    return response.data;
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _dio.get('/admin/dashboard-stats');
    return response.data;
  }

  Future<Map<String, dynamic>> checkDuplicateCase({
    required String cnic,
    required String description,
  }) async {
    final response = await _dio.post('/ai/check-duplicate', data: {
      'cnic': cnic,
      'description': description,
    });
    return response.data;
  }
}
