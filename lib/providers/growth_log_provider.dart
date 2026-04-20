import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/growth_log_model.dart';
import '../services/growth_log_service.dart';

/// Provider untuk mengelola state log pertumbuhan.
class GrowthLogProvider extends ChangeNotifier {
  final GrowthLogService _growthLogService = GrowthLogService();

  List<GrowthLogModel> _growthLogs = [];
  GrowthLogModel? _selectedGrowthLog;
  bool _isLoading = false;
  String? _errorMessage;
  String? _currentPlantId;

  List<GrowthLogModel> get growthLogs => _growthLogs;
  GrowthLogModel? get selectedGrowthLog => _selectedGrowthLog;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get growthLogCount => _growthLogs.length;
  String? get currentPlantId => _currentPlantId;

  /// Get semua log pertumbuhan untuk tanaman.
  Future<void> fetchGrowthLogs(String token, String plantId) async {
    _setLoading(true);
    _errorMessage = null;
    _currentPlantId = plantId;

    try {
      final result = await _growthLogService.getAllGrowthLogs(token, plantId);

      if (result['success'] == true) {
        _growthLogs = result['growthLogs'] as List<GrowthLogModel>;
        // Sort by tanggal_log descending (newest first)
        _growthLogs.sort((a, b) => b.tanggalLog.compareTo(a.tanggalLog));
      } else {
        _errorMessage = result['message'] as String?;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Get detail log pertumbuhan by ID.
  Future<void> fetchGrowthLogDetail(
    String token,
    String plantId,
    String id,
  ) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _growthLogService.getGrowthLogById(token, plantId, id);

      if (result['success'] == true) {
        _selectedGrowthLog = result['growthLog'] as GrowthLogModel;
      } else {
        _errorMessage = result['message'] as String?;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Create log pertumbuhan baru.
  Future<bool> createGrowthLog({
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
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _growthLogService.createGrowthLog(
        token: token,
        plantId: plantId,
        tinggi: tinggi,
        kondisiDaun: kondisiDaun,
        kondisiBatang: kondisiBatang,
        kondisiAkar: kondisiAkar,
        catatan: catatan,
        tanggalLog: tanggalLog,
        fotoFile: fotoFile,
      );

      if (result['success'] == true) {
        final newLog = result['growthLog'] as GrowthLogModel;
        _growthLogs.add(newLog);
        // Re-sort after adding
        _growthLogs.sort((a, b) => b.tanggalLog.compareTo(a.tanggalLog));
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] as String?;
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  /// Update log pertumbuhan.
  Future<bool> updateGrowthLog({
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
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _growthLogService.updateGrowthLog(
        token: token,
        plantId: plantId,
        id: id,
        tinggi: tinggi,
        kondisiDaun: kondisiDaun,
        kondisiBatang: kondisiBatang,
        kondisiAkar: kondisiAkar,
        catatan: catatan,
        tanggalLog: tanggalLog,
        fotoFile: fotoFile,
      );

      if (result['success'] == true) {
        final updatedLog = result['growthLog'] as GrowthLogModel;
        final index = _growthLogs.indexWhere((log) => log.id.toString() == id);
        if (index != -1) {
          _growthLogs[index] = updatedLog;
          // Re-sort after updating
          _growthLogs.sort((a, b) => b.tanggalLog.compareTo(a.tanggalLog));
        }
        if (_selectedGrowthLog?.id.toString() == id) {
          _selectedGrowthLog = updatedLog;
        }
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] as String?;
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  /// Delete log pertumbuhan.
  Future<bool> deleteGrowthLog(String token, String plantId, String id) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _growthLogService.deleteGrowthLog(token, plantId, id);

      if (result['success'] == true) {
        _growthLogs.removeWhere((log) => log.id.toString() == id);
        if (_selectedGrowthLog?.id.toString() == id) {
          _selectedGrowthLog = null;
        }
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] as String?;
        _setLoading(false);
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  /// Clear selected growth log.
  void clearSelectedGrowthLog() {
    _selectedGrowthLog = null;
    notifyListeners();
  }

  /// Clear error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear all data.
  void clearData() {
    _growthLogs = [];
    _selectedGrowthLog = null;
    _errorMessage = null;
    _currentPlantId = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _growthLogService.dispose();
    super.dispose();
  }

  void _setLoading(bool value) {
    _isLoading = value;
  }
}
