import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../constants/api_constants.dart';
import '../models/growth_log_model.dart';

/// Service untuk mengelola API log pertumbuhan (CRUD).
class GrowthLogService {
  final http.Client _client;

  GrowthLogService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> _getHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Get semua log pertumbuhan untuk tanaman tertentu.
  ///
  /// [token] - Token autentikasi Bearer
  /// [plantId] - ID tanaman
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'growthLogs': List<GrowthLogModel>? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> getAllGrowthLogs(
    String token,
    String plantId,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.plants}/$plantId${ApiConstants.growthLogs}',
      );

      final response = await _client
          .get(
            url,
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        debugPrint('API Response: ${response.body}');

        dynamic logsData;
        if (data.containsKey('data') && data['data'] is List) {
          logsData = data['data'];
        } else if (data.containsKey('data') && data['data'] is Map) {
          logsData = data['data']?['growth_logs'];
        } else if (data.containsKey('growth_logs')) {
          logsData = data['growth_logs'];
        } else {
          logsData = [];
        }

        final List<dynamic> logsList = logsData is List ? logsData : [];

        final growthLogs = <GrowthLogModel>[];
        for (final e in logsList) {
          if (e is Map<String, dynamic>) {
            growthLogs.add(GrowthLogModel.fromJson(e));
          } else {
            debugPrint('Invalid growth log data: $e');
          }
        }

        return {
          'success': true,
          'growthLogs': growthLogs,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data log pertumbuhan',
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

  /// Get detail log pertumbuhan by ID.
  ///
  /// [token] - Token autentikasi Bearer
  /// [plantId] - ID tanaman
  /// [id] - ID log pertumbuhan
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'growthLog': GrowthLogModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> getGrowthLogById(
    String token,
    String plantId,
    String id,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.plants}/$plantId${ApiConstants.growthLogs}/$id',
      );

      final response = await _client
          .get(
            url,
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final logData = data['data'] ?? data;
        return {
          'success': true,
          'growthLog': GrowthLogModel.fromJson(logData as Map<String, dynamic>),
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Log pertumbuhan tidak ditemukan',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil detail log pertumbuhan',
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

  /// Buat log pertumbuhan baru (dengan atau tanpa foto).
  ///
  /// [token] - Token autentikasi Bearer
  /// [plantId] - ID tanaman
  /// [tinggi] - Tinggi tanaman (opsional)
  /// [kondisiDaun] - Kondisi daun (opsional)
  /// [kondisiBatang] - Kondisi batang (opsional)
  /// [kondisiAkar] - Kondisi akar (opsional)
  /// [catatan] - Catatan tambahan (opsional)
  /// [tanggalLog] - Tanggal log (opsional)
  /// [fotoFile] - File foto dokumentasi (opsional)
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'growthLog': GrowthLogModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> createGrowthLog({
    required String token,
    required String plantId,
    double? tinggi,
    String? kondisiDaun,
    String? kondisiBatang,
    String? kondisiAkar,
    String? catatan,
    String? tanggalLog,
    File? fotoFile,
  }) async {
    if (kIsWeb && fotoFile != null) {
      return {
        'success': false,
        'message': 'Upload foto tidak support di web. Gunakan Android/iOS.',
      };
    }

    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.plants}/$plantId${ApiConstants.growthLogs}',
      );

      final request = http.MultipartRequest('POST', url);
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Tambah fields
      if (tinggi != null) request.fields['tinggi'] = tinggi.toString();
      if (kondisiDaun != null) request.fields['kondisi_daun'] = kondisiDaun;
      if (kondisiBatang != null) request.fields['kondisi_batang'] = kondisiBatang;
      if (kondisiAkar != null) request.fields['kondisi_akar'] = kondisiAkar;
      if (catatan != null) request.fields['catatan'] = catatan;
      if (tanggalLog != null) request.fields['tanggal_log'] = tanggalLog;

      // Tambah file foto jika ada
      if (fotoFile != null) {
        final fileName = fotoFile.path.split('/').last;
        final extension = fileName.split('.').last.toLowerCase();
        final contentType = _getContentType(extension);

        request.files.add(await http.MultipartFile.fromPath(
          'foto',
          fotoFile.path,
          contentType: contentType,
        ));
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: ApiConstants.timeoutSeconds),
      );
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 201 || response.statusCode == 200) {
        final logData = data['data'] ?? data;
        return {
          'success': true,
          'growthLog': GrowthLogModel.fromJson(logData as Map<String, dynamic>),
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal membuat log pertumbuhan',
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

  /// Update log pertumbuhan (dengan atau tanpa foto).
  ///
  /// [token] - Token autentikasi Bearer
  /// [plantId] - ID tanaman
  /// [id] - ID log pertumbuhan
  /// [tinggi] - Tinggi tanaman (opsional)
  /// [kondisiDaun] - Kondisi daun (opsional)
  /// [kondisiBatang] - Kondisi batang (opsional)
  /// [kondisiAkar] - Kondisi akar (opsional)
  /// [catatan] - Catatan tambahan (opsional)
  /// [tanggalLog] - Tanggal log (opsional)
  /// [fotoFile] - File foto baru (opsional)
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'growthLog': GrowthLogModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> updateGrowthLog({
    required String token,
    required String plantId,
    required String id,
    double? tinggi,
    String? kondisiDaun,
    String? kondisiBatang,
    String? kondisiAkar,
    String? catatan,
    String? tanggalLog,
    File? fotoFile,
  }) async {
    if (kIsWeb && fotoFile != null) {
      return {
        'success': false,
        'message': 'Upload foto tidak support di web. Gunakan Android/iOS.',
      };
    }

    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.plants}/$plantId${ApiConstants.growthLogs}/$id',
      );

      final request = http.MultipartRequest('PUT', url);
      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      // Tambah fields yang tidak null
      if (tinggi != null) request.fields['tinggi'] = tinggi.toString();
      if (kondisiDaun != null) request.fields['kondisi_daun'] = kondisiDaun;
      if (kondisiBatang != null) request.fields['kondisi_batang'] = kondisiBatang;
      if (kondisiAkar != null) request.fields['kondisi_akar'] = kondisiAkar;
      if (catatan != null) request.fields['catatan'] = catatan;
      if (tanggalLog != null) request.fields['tanggal_log'] = tanggalLog;

      // Tambah file foto jika ada
      if (fotoFile != null) {
        final fileName = fotoFile.path.split('/').last;
        final extension = fileName.split('.').last.toLowerCase();
        final contentType = _getContentType(extension);

        request.files.add(await http.MultipartFile.fromPath(
          'foto',
          fotoFile.path,
          contentType: contentType,
        ));
      }

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: ApiConstants.timeoutSeconds),
      );
      final response = await http.Response.fromStream(streamedResponse);

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final logData = data['data'] ?? data;
        return {
          'success': true,
          'growthLog': GrowthLogModel.fromJson(logData as Map<String, dynamic>),
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Log pertumbuhan tidak ditemukan',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengupdate log pertumbuhan',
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

  /// Hapus log pertumbuhan.
  ///
  /// [token] - Token autentikasi Bearer
  /// [plantId] - ID tanaman
  /// [id] - ID log pertumbuhan
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'message': String? (pesan success/error)
  Future<Map<String, dynamic>> deleteGrowthLog(
    String token,
    String plantId,
    String id,
  ) async {
    try {
      final url = Uri.parse(
        '${ApiConstants.baseUrl}${ApiConstants.plants}/$plantId${ApiConstants.growthLogs}/$id',
      );

      final response = await _client
          .delete(
            url,
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': data['message'] ?? 'Log pertumbuhan berhasil dihapus',
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Log pertumbuhan tidak ditemukan',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus log pertumbuhan',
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

  /// Helper untuk mendapatkan content type dari extension file.
  MediaType _getContentType(String extension) {
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'gif':
        return MediaType('image', 'gif');
      case 'webp':
        return MediaType('image', 'webp');
      default:
        return MediaType('image', 'jpeg');
    }
  }

  void dispose() {
    _client.close();
  }
}
