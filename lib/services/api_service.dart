import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiService {
  ApiService._();

  /// URL API của Server
  ///
  /// Sau này chỉ cần đổi URL này.
  static const String baseUrl =
      'https://your-server-api.com/api';

  /// Upload 1 transaction
  static Future<bool> uploadTransaction(
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/transactions'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(data),
      );

      return response.statusCode == 200 ||
          response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}