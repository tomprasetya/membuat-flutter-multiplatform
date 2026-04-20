import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';
import '../models/user_model.dart';

/// Service untuk mengelola API autentikasi.
class AuthService {
  final http.Client _client;

  AuthService({http.Client? client}) : _client = client ?? http.Client();

  /// Register pengguna baru.
  ///
  /// [nama] - Nama lengkap pengguna
  /// [email] - Email pengguna
  /// [password] - Password pengguna
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'user': UserModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register}');

      final response = await _client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'nama': nama,
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 201 || response.statusCode == 200) {
        // Sukses registrasi
        final userData = data['data']?['user'] ?? data['user'] ?? data;
        return {
          'success': true,
          'user': UserModel(
            id: userData['id']?.toString() ?? '',
            email: userData['email'] ?? email,
            name: userData['nama'] ?? nama,
            photoUrl: userData['photo_url'],
          ),
          'token': data['data']?['token'] ?? data['token'],
        };
      } else {
        // Gagal registrasi
        String? extractMessage(dynamic value) {
          if (value == null) return null;
          if (value is String) return value;
          // Jika value adalah Map/JsonMap, coba ekstrak field 'message'
          if (value is Map<String, dynamic>) {
            return value['message']?.toString() ?? value.toString();
          }
          return value.toString();
        }

        final message = extractMessage(data['message']) ?? extractMessage(data['error']);
        return {
          'success': false,
          'message': message ?? 'Registrasi gagal',
        };
      }
    } on SocketException catch (_) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      };
    } on FormatException catch (_) {
      return {
        'success': false,
        'message': 'Format response tidak valid',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  /// Login pengguna.
  ///
  /// [email] - Email pengguna
  /// [password] - Password pengguna
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'user': UserModel? (jika success)
  /// - 'token': String? (token autentikasi)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login}');

      final response = await _client
          .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({
              'email': email,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        // Sukses login
        final userData = data['data']?['user'] ?? data['user'] ?? data;
        return {
          'success': true,
          'user': UserModel(
            id: userData['id']?.toString() ?? '',
            email: userData['email'] ?? email,
            name: userData['nama'] ?? userData['name'] ?? 'Pengguna',
            photoUrl: userData['photo_url'],
          ),
          'token': data['data']?['token'] ?? data['token'],
        };
      } else {
        // Gagal login
        String? extractMessage(dynamic value) {
          if (value == null) return null;
          if (value is String) return value;
          // Jika value adalah Map/JsonMap, coba ekstrak field 'message'
          if (value is Map<String, dynamic>) {
            return value['message']?.toString() ?? value.toString();
          }
          return value.toString();
        }

        final message = extractMessage(data['message']) ?? extractMessage(data['error']);
        return {
          'success': false,
          'message': message ?? 'Login gagal',
        };
      }
    } on SocketException catch (_) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      };
    } on FormatException catch (_) {
      return {
        'success': false,
        'message': 'Format response tidak valid',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  /// Mendapatkan data pengguna yang sedang login.
  Future<Map<String, dynamic>> getCurrentUser(String token) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.me}');

      final response = await _client
          .get(
            url,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final userData = data['data']?['user'] ?? data['user'] ?? data;
        return {
          'success': true,
          'user': UserModel(
            id: userData['id']?.toString() ?? '',
            email: userData['email'] ?? '',
            name: userData['nama'] ?? userData['name'] ?? 'Pengguna',
            photoUrl: userData['photo_url'],
          ),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mendapatkan data pengguna',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  void dispose() {
    _client.close();
  }
}
