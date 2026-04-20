import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../constants/api_constants.dart';
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/plant_provider.dart';

/// Halaman form tambah/edit tanaman.
class PlantFormScreen extends StatefulWidget {
  final String? plantId;

  const PlantFormScreen({super.key, this.plantId});

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _jenisController = TextEditingController();
  final _tanggalController = TextEditingController();

  String _status = 'aktif';
  File? _selectedImage;
  String? _existingImageUrl;
  bool _isEdit = false;
  bool _isLoading = false;

  final List<String> _statusOptions = ['aktif', 'panen', 'mati'];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.plantId != null;
    if (_isEdit) {
      _loadPlantData();
    }
  }

  void _loadPlantData() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();
      final plantProvider = context.read<PlantProvider>();

      if (widget.plantId != null && authProvider.token != null) {
        await plantProvider.fetchPlantDetail(authProvider.token!, widget.plantId!);

        if (plantProvider.selectedPlant != null && mounted) {
          final plant = plantProvider.selectedPlant!;
          setState(() {
            _namaController.text = plant.namaTanaman;
            _jenisController.text = plant.jenis;
            _tanggalController.text = plant.tanggalTanam;
            _status = plant.status;
            _existingImageUrl = plant.fotoUrl;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _jenisController.dispose();
    _tanggalController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (picked != null) {
      setState(() {
        _tanggalController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  /// Build full image URL dari path API
  String? _getImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    final base = ApiConstants.baseUrl.replaceAll('/api/v1', '');
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$cleanPath';
  }

  Future<void> _savePlant() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final plantProvider = context.read<PlantProvider>();

    bool success;
    if (_isEdit) {
      success = await plantProvider.updatePlant(
        token: authProvider.token!,
        id: widget.plantId!,
        namaTanaman: _namaController.text,
        jenis: _jenisController.text,
        tanggalTanam: _tanggalController.text,
        status: _status,
        fotoFile: _selectedImage,
      );
    } else {
      success = await plantProvider.createPlant(
        token: authProvider.token!,
        namaTanaman: _namaController.text,
        jenis: _jenisController.text,
        tanggalTanam: _tanggalController.text,
        status: _status,
        fotoFile: _selectedImage,
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? 'Tanaman diperbarui' : 'Tanaman ditambahkan')),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(plantProvider.errorMessage ?? 'Gagal menyimpan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final plantProvider = context.watch<PlantProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          _isEdit ? 'Edit Tanaman' : 'Tambah Tanaman',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Foto Section
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                      image: _selectedImage != null
                          ? DecorationImage(
                              image: FileImage(_selectedImage!),
                              fit: BoxFit.cover,
                            )
                          : _getImageUrl(_existingImageUrl) != null
                              ? DecorationImage(
                                  image: NetworkImage(_getImageUrl(_existingImageUrl)!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                    ),
                    child: _selectedImage == null && _getImageUrl(_existingImageUrl) == null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.camera_alt, color: AppColors.primary, size: 40),
                              const SizedBox(height: 8),
                              Text(
                                'Tap untuk pilih foto',
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ],
                          )
                        : Stack(
                            alignment: Alignment.topRight,
                            children: [
                              const SizedBox.expand(),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedImage = null;
                                    _existingImageUrl = null;
                                  });
                                },
                                child: Container(
                                  margin: const EdgeInsets.all(8),
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close, color: Colors.white, size: 20),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Nama Tanaman
              TextFormField(
                controller: _namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Tanaman',
                  hintText: 'Contoh: Mangga',
                  prefixIcon: const Icon(Icons.local_florist),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nama tanaman wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Jenis
              TextFormField(
                controller: _jenisController,
                decoration: InputDecoration(
                  labelText: 'Jenis',
                  hintText: 'Contoh: Buah, Sayuran, Hias',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Jenis wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Tanggal Tanam
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: _selectDate,
                decoration: InputDecoration(
                  labelText: 'Tanggal Tanam',
                  hintText: 'Pilih tanggal',
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tanggal tanam wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Status Dropdown
              DropdownButtonFormField<String>(
                value: _status,
                decoration: InputDecoration(
                  labelText: 'Status',
                  prefixIcon: const Icon(Icons.info_outline),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                items: _statusOptions.map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status.capitalize()),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _status = value);
                  }
                },
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading || plantProvider.isLoading ? null : _savePlant,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading || plantProvider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Tambah Tanaman'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }
}
