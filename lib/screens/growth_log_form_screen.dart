import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../constants/api_constants.dart';
import '../constants/app_colors.dart';
import '../providers/auth_provider.dart';
import '../providers/growth_log_provider.dart';

/// Halaman form tambah/edit log pertumbuhan.
class GrowthLogFormScreen extends StatefulWidget {
  final String plantId;
  final String? id;
  final String plantName;

  const GrowthLogFormScreen({
    super.key,
    required this.plantId,
    this.id,
    required this.plantName,
  });

  @override
  State<GrowthLogFormScreen> createState() => _GrowthLogFormScreenState();
}

class _GrowthLogFormScreenState extends State<GrowthLogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tinggiController = TextEditingController();
  final _kondisiDaunController = TextEditingController();
  final _kondisiBatangController = TextEditingController();
  final _kondisiAkarController = TextEditingController();
  final _catatanController = TextEditingController();
  final _tanggalController = TextEditingController();

  File? _selectedImage;
  String? _existingImageUrl;
  bool _isEdit = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isEdit = widget.id != null;
    _tanggalController.text = DateFormat('yyyy-MM-dd').format(DateTime.now());
    if (_isEdit) {
      _loadGrowthLogData();
    }
  }

  void _loadGrowthLogData() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();
      final growthLogProvider = context.read<GrowthLogProvider>();

      if (widget.id != null && authProvider.token != null) {
        await growthLogProvider.fetchGrowthLogDetail(
          authProvider.token!,
          widget.plantId,
          widget.id!,
        );

        if (growthLogProvider.selectedGrowthLog != null && mounted) {
          final log = growthLogProvider.selectedGrowthLog!;
          setState(() {
            if (log.tinggi != null) {
              _tinggiController.text = log.tinggi.toString();
            }
            _kondisiDaunController.text = log.kondisiDaun ?? '';
            _kondisiBatangController.text = log.kondisiBatang ?? '';
            _kondisiAkarController.text = log.kondisiAkar ?? '';
            _catatanController.text = log.catatan ?? '';
            _tanggalController.text = _formatDateForInput(log.tanggalLog);
            _existingImageUrl = log.fotoUrl;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _tinggiController.dispose();
    _kondisiDaunController.dispose();
    _kondisiBatangController.dispose();
    _kondisiAkarController.dispose();
    _catatanController.dispose();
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

  /// Format tanggal ISO ke format yyyy-MM-dd untuk input
  String _formatDateForInput(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return DateFormat('yyyy-MM-dd').format(dt);
    } catch (e) {
      return isoDate;
    }
  }

  Future<void> _saveGrowthLog() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final growthLogProvider = context.read<GrowthLogProvider>();

    final tinggi = _tinggiController.text.isNotEmpty
        ? double.tryParse(_tinggiController.text)
        : null;

    bool success;
    if (_isEdit) {
      success = await growthLogProvider.updateGrowthLog(
        token: authProvider.token!,
        plantId: widget.plantId,
        id: widget.id!,
        tinggi: tinggi,
        kondisiDaun: _kondisiDaunController.text.isNotEmpty ? _kondisiDaunController.text : null,
        kondisiBatang: _kondisiBatangController.text.isNotEmpty ? _kondisiBatangController.text : null,
        kondisiAkar: _kondisiAkarController.text.isNotEmpty ? _kondisiAkarController.text : null,
        catatan: _catatanController.text.isNotEmpty ? _catatanController.text : null,
        tanggalLog: _tanggalController.text,
        fotoFile: _selectedImage,
      );
    } else {
      success = await growthLogProvider.createGrowthLog(
        token: authProvider.token!,
        plantId: widget.plantId,
        tinggi: tinggi,
        kondisiDaun: _kondisiDaunController.text.isNotEmpty ? _kondisiDaunController.text : null,
        kondisiBatang: _kondisiBatangController.text.isNotEmpty ? _kondisiBatangController.text : null,
        kondisiAkar: _kondisiAkarController.text.isNotEmpty ? _kondisiAkarController.text : null,
        catatan: _catatanController.text.isNotEmpty ? _catatanController.text : null,
        tanggalLog: _tanggalController.text,
        fotoFile: _selectedImage,
      );
    }

    if (mounted) {
      setState(() => _isLoading = false);

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_isEdit ? 'Log pertumbuhan diperbarui' : 'Log pertumbuhan ditambahkan')),
        );
        context.pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(growthLogProvider.errorMessage ?? 'Gagal menyimpan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final growthLogProvider = context.watch<GrowthLogProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          _isEdit ? 'Edit Log Pertumbuhan' : 'Catat Pertumbuhan',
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
              // Plant name info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.local_florist, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.plantName,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Foto Section
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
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
                                'Tap untuk pilih foto dokumentasi',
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

              // Tanggal Log
              TextFormField(
                controller: _tanggalController,
                readOnly: true,
                onTap: _selectDate,
                decoration: InputDecoration(
                  labelText: 'Tanggal Pencatatan *',
                  hintText: 'Pilih tanggal',
                  prefixIcon: const Icon(Icons.calendar_today),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Tanggal pencatatan wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Tinggi Tanaman
              TextFormField(
                controller: _tinggiController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                ],
                decoration: InputDecoration(
                  labelText: 'Tinggi Tanaman (cm)',
                  hintText: 'Contoh: 25.5',
                  prefixIcon: const Icon(Icons.height),
                  suffixText: 'cm',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),

              // Kondisi Daun
              TextFormField(
                controller: _kondisiDaunController,
                decoration: InputDecoration(
                  labelText: 'Kondisi Daun',
                  hintText: 'Contoh: Hijau segar, tidak ada kuning',
                  prefixIcon: const Icon(Icons.eco, color: Colors.green),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Kondisi Batang
              TextFormField(
                controller: _kondisiBatangController,
                decoration: InputDecoration(
                  labelText: 'Kondisi Batang',
                  hintText: 'Contoh: Kokoh, tidak ada gejala busuk',
                  prefixIcon: const Icon(Icons.account_tree, color: Colors.brown),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Kondisi Akar
              TextFormField(
                controller: _kondisiAkarController,
                decoration: InputDecoration(
                  labelText: 'Kondisi Akar',
                  hintText: 'Contoh: Baik, tidak keluar dari pot',
                  prefixIcon: const Icon(Icons.grass, color: Colors.orange),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),

              // Catatan
              TextFormField(
                controller: _catatanController,
                decoration: InputDecoration(
                  labelText: 'Catatan Tambahan',
                  hintText: 'Contoh: Pertumbuhan bagus, tambah pupuk minggu depan',
                  prefixIcon: const Icon(Icons.note),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  alignLabelWithHint: true,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading || growthLogProvider.isLoading ? null : _saveGrowthLog,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading || growthLogProvider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Log'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
