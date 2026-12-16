import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class ApiService {
  static const String _envUrl = String.fromEnvironment('API_URL', defaultValue: '');
  static String? overrideBaseUrl;

  static String get baseUrl {
    if (overrideBaseUrl != null && overrideBaseUrl!.trim().isNotEmpty) {
      return overrideBaseUrl!.trim().replaceAll(RegExp(r'/+$'), '');
    }
    if (_envUrl.isNotEmpty) {
      return _envUrl.replaceAll(RegExp(r'/+$'), '');
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://localhost:8000';
  }

  static Future<PatientUser> loginUser({
    required String phone,
    required String password,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/user/login'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'phone': phone.trim(), 'password': password}),
        )
        .timeout(const Duration(seconds: 6));

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 200) {
      return PatientUser.fromAuthJson(data);
    }
    throw Exception(data['detail'] ?? 'Invalid mobile number or password');
  }

  static Future<PatientUser> registerUser({
    required String name,
    required String phone,
    required String password,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/user/register'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'name': name.trim(),
            'phone': phone.trim(),
            'password': password,
            'language': 'en',
          }),
        )
        .timeout(const Duration(seconds: 6));

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (res.statusCode == 201 || res.statusCode == 200) {
      return PatientUser.fromAuthJson(data);
    }
    throw Exception(data['detail'] ?? 'Registration failed');
  }

  static Future<List<DoctorModel>> getDoctors() async {
    final res = await http
        .get(Uri.parse('$baseUrl/api/doctors'))
        .timeout(const Duration(seconds: 6));

    if (res.statusCode == 200) {
      final list = jsonDecode(res.body) as List<dynamic>;
      return list
          .map((e) => DoctorModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to load doctors (${res.statusCode})');
  }

  static Future<Map<String, dynamic>> simulateWhatsApp({
    required String phone,
    required String message,
    required String doctorId,
  }) async {
    final res = await http
        .post(
          Uri.parse('$baseUrl/api/simulate/message'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'phone': phone,
            'message': message,
            'doctor_id': doctorId,
          }),
        )
        .timeout(const Duration(seconds: 8));

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }
    throw Exception('Unable to reach SmartDoctor backend (${res.statusCode})');
  }
}
