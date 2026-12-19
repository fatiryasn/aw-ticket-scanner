// lib/services/api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  //url api
  static String get baseUrl {
    return dotenv.env['API_URL'] ?? 'https://adminwisata.com/api';
  }

  static const String apiKeyKey = 'api_key';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  //init default key
  Future<void> initializeDefaultKey() async {
    final existingKey = await _storage.read(key: apiKeyKey);
    if (existingKey == null) {
      final defaultKey = dotenv.env['DEFAULT_API_KEY'];
      if (defaultKey != null && defaultKey.isNotEmpty) {
        await _storage.write(key: apiKeyKey, value: defaultKey);
      }
    }
  }

  //save api key
  Future<void> saveApiKey(String key) async {
    await _storage.write(key: apiKeyKey, value: key);
  }

  //retrieve api key
  Future<String?> getApiKey() async {
    return await _storage.read(key: apiKeyKey);
  }

  //build headers with api key
  Future<Map<String, String>> _getHeaders() async {
    final apiKey = await getApiKey();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'X-API-Key': apiKey ?? '',
    };
  }

  //test ping
  Future<bool> ping() async {
    try {
      final headers = await _getHeaders();
      final uri = Uri.parse('$baseUrl/ping');
      final response = await http
          .get(uri, headers: headers)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Timeout'),
          );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Get ticket by code
  Future<Map<String, dynamic>?> getTicketByCode(String code) async {
    try {
      print('🔍 Searching for ticket with code: "$code"');

      final headers = await _getHeaders();
      final uri = Uri.parse('$baseUrl/ticket/code/$code');
      print('📡 GET $uri');
      print(
        '📤 Headers: ${headers.map((k, v) => MapEntry(k, k == 'X-API-Key' ? '••••••' : v))}',
      ); // mask API key

      final response = await http
          .get(uri, headers: headers)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Timeout'),
          );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body)['data'] as Map<String, dynamic>;
        print('✅ Ticket found: ${data['code']}');
        return data;
      } else {
        print('❌ Request failed with status ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('❌ Exception in getTicketByCode: $e');
      return null;
    }
  }

  // Check in ticket
  Future<bool> checkIn(String ticketId) async {
    try {
      print('🔍 Checking in ticket with ID: $ticketId');

      final headers = await _getHeaders();
      final uri = Uri.parse('$baseUrl/ticket/$ticketId/check-in');
      print('📡 POST $uri');
      print(
        '📤 Headers: ${headers.map((k, v) => MapEntry(k, k == 'X-API-Key' ? '••••••' : v))}',
      );

      final response = await http
          .post(uri, headers: headers)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => throw Exception('Timeout'),
          );

      print('📥 Response status: ${response.statusCode}');
      print('📥 Response body: ${response.body}');

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Exception in checkIn: $e');
      return false;
    }
  }        
}
