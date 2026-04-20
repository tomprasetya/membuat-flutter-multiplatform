import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../constants/api_constants.dart';
import '../models/plant_model.dart';

/// Service untuk mengelola API tanaman (CRUD).
class PlantService {
  final http.Client _client;

  PlantService({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> _getHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  /// Get semua tanaman user login.
  ///
  /// [token] - Token autentikasi Bearer
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'plants': List<PlantModel>? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> getAllPlants(String token) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.plants}');

      final response = await _client
          .get(
            url,
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        // Debug: print raw response
        debugPrint('API Response: ${response.body}');
        debugPrint('Parsed data: $data');

        // Handle various response formats
        dynamic plantsData;
        if (data.containsKey('data') && data['data'] is List) {
          // Format: {data: [plants]}
          plantsData = data['data'];
        } else if (data.containsKey('data') && data['data'] is Map) {
          plantsData = data['data']?['plants'];
        } else if (data.containsKey('plants')) {
          plantsData = data['plants'];
        } else if (data is List) {
          plantsData = data;
        } else {
          plantsData = [];
        }

        final List<dynamic> plantsList = plantsData is List ? plantsData : [];

        final plants = <PlantModel>[];
        for (final e in plantsList) {
          if (e is Map<String, dynamic>) {
            plants.add(PlantModel.fromJson(e));
          } else {
            debugPrint('Invalid plant data: $e');
          }
        }

        return {
          'success': true,
          'plants': plants,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data tanaman',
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

  /// Get detail tanaman by ID.
  ///
  /// [token] - Token autentikasi Bearer
  /// [id] - ID tanaman
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'plant': PlantModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> getPlantById(String token, String id) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.plants}/$id');

      final response = await _client
          .get(
            url,
            headers: _getHeaders(token),
          )
          .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        final plantData = data['data']?['plant'] ?? data['plant'] ?? data['data'] ?? data;
        return {
          'success': true,
          'plant': PlantModel.fromJson(plantData as Map<String, dynamic>),
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Tanaman tidak ditemukan',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil detail tanaman',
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

  /// Buat tanaman baru (dengan atau tanpa foto).
  ///
  /// [token] - Token autentikasi Bearer
  /// [namaTanaman] - Nama tanaman
  /// [jenis] - Jenis tanaman
  /// [tanggalTanam] - Tanggal tanam (format: YYYY-MM-DD)
  /// [status] - Status tanaman (default: 'aktif')
  /// [fotoFile] - File foto tanaman (opsional)
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'plant': PlantModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> createPlant({
    required String token,
    required String namaTanaman,
    required String jenis,
    required String tanggalTanam,
    String status = 'aktif',
    File? fotoFile,
  }) async {
    // Web tidak support File upload via dart:io
    if (kIsWeb && fotoFile != null) {
      return {
        'success': false,
        'message': 'Upload foto tidak support di web. Gunakan Android/iOS.',
      };
    }

    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.plants}');

      if (fotoFile != null) {
        // Multipart request untuk upload dengan foto (native only)
        final request = http.MultipartRequest('POST', url);
        request.headers['Authorization'] = 'Bearer $token';
        request.headers['Accept'] = 'application/json';

        // Tambah fields
        request.fields['nama_tanaman'] = namaTanaman;
        request.fields['jenis'] = jenis;
        request.fields['tanggal_tanam'] = tanggalTanam;
        request.fields['status'] = status;

        // Tambah file foto
        final fileName = fotoFile.path.split('/').last;
        final extension = fileName.split('.').last.toLowerCase();
        final contentType = _getContentType(extension);

        request.files.add(await http.MultipartFile.fromPath(
          'foto',
          fotoFile.path,
          contentType: contentType,
        ));

        final streamedResponse = await request.send().timeout(
          const Duration(seconds: ApiConstants.timeoutSeconds),
        );
        final response = await http.Response.fromStream(streamedResponse);

        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (response.statusCode == 201 || response.statusCode == 200) {
          final plantData = data['data']?['plant'] ?? data['plant'] ?? data['data'] ?? data;
          return {
            'success': true,
            'plant': PlantModel.fromJson(plantData as Map<String, dynamic>),
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Gagal membuat tanaman',
          };
        }
      } else {
        // JSON request tanpa foto
        final response = await _client
            .post(
              url,
              headers: _getHeaders(token),
              body: jsonEncode({
                'nama_tanaman': namaTanaman,
                'jenis': jenis,
                'tanggal_tanam': tanggalTanam,
                'status': status,
              }),
            )
            .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (response.statusCode == 201 || response.statusCode == 200) {
          final plantData = data['data']?['plant'] ?? data['plant'] ?? data['data'] ?? data;
          return {
            'success': true,
            'plant': PlantModel.fromJson(plantData as Map<String, dynamic>),
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Gagal membuat tanaman',
          };
        }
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

  /// Update tanaman (dengan atau tanpa foto).
  ///
  /// [token] - Token autentikasi Bearer
  /// [id] - ID tanaman
  /// [namaTanaman] - Nama tanaman (opsional)
  /// [jenis] - Jenis tanaman (opsional)
  /// [tanggalTanam] - Tanggal tanam (opsional)
  /// [status] - Status tanaman (opsional)
  /// [fotoFile] - File foto tanaman baru (opsional)
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'plant': PlantModel? (jika success)
  /// - 'message': String? (pesan error jika gagal)
  Future<Map<String, dynamic>> updatePlant({
    required String token,
    required String id,
    String? namaTanaman,
    String? jenis,
    String? tanggalTanam,
    String? status,
    File? fotoFile,
  }) async {
    // Web tidak support File upload via dart:io
    if (kIsWeb && fotoFile != null) {
      return {
        'success': false,
        'message': 'Upload foto tidak support di web. Gunakan Android/iOS.',
      };
    }

    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.plants}/$id');

      if (fotoFile != null || (namaTanaman == null && jenis == null && tanggalTanam == null && status == null)) {
        // Multipart request untuk upload dengan foto atau form data (native only)
        final request = http.MultipartRequest('PUT', url);
        request.headers['Authorization'] = 'Bearer $token';
        request.headers['Accept'] = 'application/json';

        // Tambah fields yang tidak null
        if (namaTanaman != null) request.fields['nama_tanaman'] = namaTanaman;
        if (jenis != null) request.fields['jenis'] = jenis;
        if (tanggalTanam != null) request.fields['tanggal_tanam'] = tanggalTanam;
        if (status != null) request.fields['status'] = status;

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
          final plantData = data['data']?['plant'] ?? data['plant'] ?? data['data'] ?? data;
          return {
            'success': true,
            'plant': PlantModel.fromJson(plantData as Map<String, dynamic>),
          };
        } else if (response.statusCode == 404) {
          return {
            'success': false,
            'message': 'Tanaman tidak ditemukan',
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Gagal mengupdate tanaman',
          };
        }
      } else {
        // JSON request tanpa foto
        final Map<String, dynamic> body = {};
        if (namaTanaman != null) body['nama_tanaman'] = namaTanaman;
        if (jenis != null) body['jenis'] = jenis;
        if (tanggalTanam != null) body['tanggal_tanam'] = tanggalTanam;
        if (status != null) body['status'] = status;

        final response = await _client
            .put(
              url,
              headers: _getHeaders(token),
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: ApiConstants.timeoutSeconds));

        final data = jsonDecode(response.body) as Map<String, dynamic>;

        if (response.statusCode == 200) {
          final plantData = data['data']?['plant'] ?? data['plant'] ?? data['data'] ?? data;
          return {
            'success': true,
            'plant': PlantModel.fromJson(plantData as Map<String, dynamic>),
          };
        } else if (response.statusCode == 404) {
          return {
            'success': false,
            'message': 'Tanaman tidak ditemukan',
          };
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Gagal mengupdate tanaman',
          };
        }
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

  /// Hapus tanaman.
  ///
  /// [token] - Token autentikasi Bearer
  /// [id] - ID tanaman
  ///
  /// Returns [Map] dengan key:
  /// - 'success': bool
  /// - 'message': String? (pesan success/error)
  Future<Map<String, dynamic>> deletePlant(String token, String id) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.plants}/$id');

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
          'message': data['message'] ?? 'Tanaman berhasil dihapus',
        };
      } else if (response.statusCode == 404) {
        return {
          'success': false,
          'message': 'Tanaman tidak ditemukan',
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus tanaman',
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
