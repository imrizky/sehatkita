import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config.dart';

class ApiService {
  ApiService({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage();
  final FlutterSecureStorage _storage;
  String? activeProfileId;
  Future<Map<String, dynamic>> request(String path,
      {String method = 'GET',
      Map<String, dynamic>? body,
      bool auth = true}) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}/$path');
    final token = auth ? await _storage.read(key: 'token') : null;
    final headers = <String, String>{
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
      if (auth && activeProfileId != null) 'X-Profil-Id': activeProfileId!
    };
    final req = http.Request(method, uri)..headers.addAll(headers);
    if (body != null) req.body = jsonEncode(body);
    try {
      final streamed = await req.send().timeout(const Duration(seconds: 20));
      final response = await http.Response.fromStream(streamed);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (response.statusCode >= 400 || data['success'] != true) {
        throw Exception(data['message'] ?? 'Permintaan gagal.');
      }
      return data;
    } catch (e) {
      if (e is Exception && e.toString().startsWith('Exception:')) rethrow;
      throw Exception(
          'Tidak dapat terhubung ke server. Periksa jaringan dan alamat API.');
    }
  }

  Future<void> saveToken(String token) =>
      _storage.write(key: 'token', value: token);
  Future<void> clearToken() => _storage.delete(key: 'token');
  Future<String?> readToken() => _storage.read(key: 'token');
  Future<String?> readPreference(String key) => _storage.read(key: 'pref_$key');
  Future<void> savePreference(String key, String value) =>
      _storage.write(key: 'pref_$key', value: value);
}
