import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants/api_constants.dart';
import '../constants/app_colors.dart';
import '../constants/app_routes.dart';
import '../providers/auth_provider.dart';
import '../providers/plant_provider.dart';

/// Halaman daftar tanaman.
class PlantListScreen extends StatefulWidget {
  const PlantListScreen({super.key});

  @override
  State<PlantListScreen> createState() => _PlantListScreenState();
}

class _PlantListScreenState extends State<PlantListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPlants();
    });
  }

  void _loadPlants() {
    final authProvider = context.read<AuthProvider>();
    final plantProvider = context.read<PlantProvider>();
    if (authProvider.token != null) {
      plantProvider.fetchPlants(authProvider.token!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plantProvider = context.watch<PlantProvider>();
    final plants = plantProvider.plants;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Tanaman Saya',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go(AppRoutes.dashboard),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadPlants(),
        child: _buildBody(context, plantProvider, plants),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.plantForm),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }

  Widget _buildBody(BuildContext context, PlantProvider plantProvider, List plants) {
    if (plantProvider.isLoading && plants.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (plantProvider.errorMessage != null && plants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              plantProvider.errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadPlants,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (plants.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_florist_outlined, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              'Belum ada tanaman',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap tombol + untuk menambahkan',
              style: TextStyle(color: AppColors.textHint),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: plants.length,
      itemBuilder: (context, index) {
        final plant = plants[index];
        return _buildPlantCard(context, plant);
      },
    );
  }

  Widget _buildPlantCard(BuildContext context, plant) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => context.push('${AppRoutes.plantForm}?id=${plant.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Foto atau placeholder
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  image: _getImageUrl(plant.fotoUrl) != null
                      ? DecorationImage(
                          image: NetworkImage(_getImageUrl(plant.fotoUrl)!),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: _getImageUrl(plant.fotoUrl) == null
                    ? Icon(Icons.local_florist, color: AppColors.primary, size: 40)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.namaTanaman,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      plant.jenis,
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildStatusChip(plant.status),
                        const SizedBox(width: 8),
                        Icon(Icons.calendar_today, size: 14, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            _formatDate(plant.tanggalTanam),
                            style: TextStyle(fontSize: 12, color: AppColors.textHint),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) async {
                  if (value == 'edit') {
                    context.push('${AppRoutes.plantForm}?id=${plant.id}');
                  } else if (value == 'growth_logs') {
                    context.push('/plants/${plant.id}/growth-logs');
                  } else if (value == 'delete') {
                    _confirmDelete(context, plant.id, plant.namaTanaman);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  const PopupMenuItem(
                    value: 'growth_logs',
                    child: Row(
                      children: [
                        Icon(Icons.trending_up, size: 18, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Log Pertumbuhan'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(value: 'delete', child: Text('Hapus', style: TextStyle(color: Colors.red))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'aktif':
        color = Colors.green;
        break;
      case 'panen':
        color = Colors.orange;
        break;
      case 'mati':
        color = Colors.red;
        break;
      default:
        color = AppColors.textHint;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status,
        style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.w500),
      ),
    );
  }

  /// Build full image URL dari path API
  String? _getImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    // Kalau sudah full URL, return as-is
    if (path.startsWith('http')) return path;
    // Prepend base URL tanpa /api/v1
    final base = ApiConstants.baseUrl.replaceAll('/api/v1', '');
    // Hapus leading slash kalau ada
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$cleanPath';
  }

  /// Format tanggal dari ISO ke readable format
  String _formatDate(String isoDate) {
    try {
      // Parse ISO date
      final dt = DateTime.parse(isoDate);
      return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    } catch (e) {
      // Kalau gagal parse, return as-is (truncate kalau terlalu panjang)
      if (isoDate.length > 10) {
        return isoDate.substring(0, 10);
      }
      return isoDate;
    }
  }

  void _confirmDelete(BuildContext context, String plantId, String plantName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Tanaman'),
        content: Text('Yakin ingin menghapus "$plantName"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = context.read<AuthProvider>();
              final plantProvider = context.read<PlantProvider>();
              final success = await plantProvider.deletePlant(authProvider.token!, plantId);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tanaman berhasil dihapus')),
                );
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
