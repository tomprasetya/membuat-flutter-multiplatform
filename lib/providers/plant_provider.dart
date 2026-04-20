import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/plant_model.dart';
import '../services/plant_service.dart';

/// Provider untuk mengelola state tanaman.
class PlantProvider extends ChangeNotifier {
  final PlantService _plantService = PlantService();

  List<PlantModel> _plants = [];
  PlantModel? _selectedPlant;
  bool _isLoading = false;
  String? _errorMessage;

  List<PlantModel> get plants => _plants;
  PlantModel? get selectedPlant => _selectedPlant;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get plantCount => _plants.length;

  /// Get semua tanaman.
  Future<void> fetchPlants(String token) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _plantService.getAllPlants(token);

      debugPrint('Provider result: $result');
      debugPrint('Plants count: ${(result['plants'] as List?)?.length ?? 0}');

      if (result['success'] == true) {
        _plants = result['plants'] as List<PlantModel>;
        debugPrint('Plants loaded: ${_plants.length}');
      } else {
        _errorMessage = result['message'] as String?;
        debugPrint('Error: $_errorMessage');
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Get detail tanaman by ID.
  Future<void> fetchPlantDetail(String token, String id) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _plantService.getPlantById(token, id);

      if (result['success'] == true) {
        _selectedPlant = result['plant'] as PlantModel;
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

  /// Create tanaman baru.
  Future<bool> createPlant({
    required String token,
    required String namaTanaman,
    required String jenis,
    required String tanggalTanam,
    String status = 'aktif',
    File? fotoFile,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _plantService.createPlant(
        token: token,
        namaTanaman: namaTanaman,
        jenis: jenis,
        tanggalTanam: tanggalTanam,
        status: status,
        fotoFile: fotoFile,
      );

      if (result['success'] == true) {
        final newPlant = result['plant'] as PlantModel;
        _plants.add(newPlant);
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

  /// Update tanaman.
  Future<bool> updatePlant({
    required String token,
    required String id,
    String? namaTanaman,
    String? jenis,
    String? tanggalTanam,
    String? status,
    File? fotoFile,
  }) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _plantService.updatePlant(
        token: token,
        id: id,
        namaTanaman: namaTanaman,
        jenis: jenis,
        tanggalTanam: tanggalTanam,
        status: status,
        fotoFile: fotoFile,
      );

      if (result['success'] == true) {
        final updatedPlant = result['plant'] as PlantModel;
        final index = _plants.indexWhere((p) => p.id == id);
        if (index != -1) {
          _plants[index] = updatedPlant;
        }
        if (_selectedPlant?.id == id) {
          _selectedPlant = updatedPlant;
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

  /// Delete tanaman.
  Future<bool> deletePlant(String token, String id) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      final result = await _plantService.deletePlant(token, id);

      if (result['success'] == true) {
        _plants.removeWhere((p) => p.id == id);
        if (_selectedPlant?.id == id) {
          _selectedPlant = null;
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

  /// Clear selected plant.
  void clearSelectedPlant() {
    _selectedPlant = null;
    notifyListeners();
  }

  /// Clear error message.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _plantService.dispose();
    super.dispose();
  }

  void _setLoading(bool value) {
    _isLoading = value;
  }
}
