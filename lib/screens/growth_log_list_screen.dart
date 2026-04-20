import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../constants/api_constants.dart';
import '../constants/app_colors.dart';
import '../models/plant_model.dart';
import '../providers/auth_provider.dart';
import '../providers/growth_log_provider.dart';

/// Halaman daftar log pertumbuhan tanaman.
class GrowthLogListScreen extends StatefulWidget {
  final String plantId;
  final PlantModel? plant;

  const GrowthLogListScreen({super.key, required this.plantId, this.plant});

  @override
  State<GrowthLogListScreen> createState() => _GrowthLogListScreenState();
}

class _GrowthLogListScreenState extends State<GrowthLogListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGrowthLogs();
    });
  }

  void _loadGrowthLogs() {
    final authProvider = context.read<AuthProvider>();
    final growthLogProvider = context.read<GrowthLogProvider>();
    if (authProvider.token != null) {
      growthLogProvider.fetchGrowthLogs(authProvider.token!, widget.plantId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final growthLogProvider = context.watch<GrowthLogProvider>();
    final growthLogs = growthLogProvider.growthLogs;
    final plantName = widget.plant?.namaTanaman ?? 'Tanaman';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Text(
          'Log Pertumbuhan',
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
      body: RefreshIndicator(
        onRefresh: () async => _loadGrowthLogs(),
        child: _buildBody(context, growthLogProvider, growthLogs),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(
          '/plants/${widget.plantId}/growth-logs/form?plantName=${Uri.encodeComponent(plantName)}',
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add),
        label: const Text('Catat Pertumbuhan'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    GrowthLogProvider provider,
    List growthLogs,
  ) {
    if (provider.isLoading && growthLogs.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && growthLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(
              provider.errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.error),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadGrowthLogs,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    if (growthLogs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.trending_up_outlined, size: 64, color: AppColors.textHint),
            const SizedBox(height: 16),
            Text(
              'Belum ada log pertumbuhan',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap tombol + untuk mencatat pertumbuhan pertama',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textHint),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: growthLogs.length,
      itemBuilder: (context, index) {
        final log = growthLogs[index];
        return _buildGrowthLogCard(context, log);
      },
    );
  }

  Widget _buildGrowthLogCard(BuildContext context, log) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _navigateToEdit(context, log),
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with date
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(log.tanggalLog),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  const Spacer(),
                  if (log.tinggi != null)
                    Row(
                      children: [
                        Icon(Icons.height, size: 16, color: AppColors.textSecondary),
                        const SizedBox(width: 4),
                        Text(
                          '${log.tinggi} cm',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            // Content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Photo if available
                  if (log.fotoUrl != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _getImageUrl(log.fotoUrl)!,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                height: 150,
                                color: Colors.grey[300],
                                child: const Center(
                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              ),
                        ),
                      ),
                    ),
                  // Conditions
                  if (log.kondisiDaun != null || log.kondisiBatang != null || log.kondisiAkar != null)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (log.kondisiDaun != null)
                          _buildConditionChip('Daun', log.kondisiDaun, Icons.eco, Colors.green),
                        if (log.kondisiBatang != null)
                          _buildConditionChip('Batang', log.kondisiBatang, Icons.account_tree, Colors.brown),
                        if (log.kondisiAkar != null)
                          _buildConditionChip('Akar', log.kondisiAkar, Icons.grass, Colors.orange),
                      ],
                    ),
                  // Notes
                  if (log.catatan != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      log.catatan,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Actions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _navigateToEdit(context, log),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => _confirmDelete(context, log),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionChip(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            '$label: $value',
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToEdit(BuildContext context, log) {
    context.push(
      '/plants/${widget.plantId}/growth-logs/form?id=${log.id}&plantName=${Uri.encodeComponent(widget.plant?.namaTanaman ?? 'Tanaman')}',
    );
  }

  /// Build full image URL dari path API
  String? _getImageUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http')) return path;
    final base = ApiConstants.baseUrl.replaceAll('/api/v1', '');
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    return '$base/$cleanPath';
  }

  /// Format tanggal dari ISO ke readable format
  String _formatDate(String isoDate) {
    try {
      final dt = DateTime.parse(isoDate);
      return '${dt.day.toString().padLeft(2, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.year}';
    } catch (e) {
      if (isoDate.length > 10) {
        return isoDate.substring(0, 10);
      }
      return isoDate;
    }
  }

  void _confirmDelete(BuildContext context, log) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Log Pertumbuhan'),
        content: Text('Yakin ingin menghapus log dari tanggal ${_formatDate(log.tanggalLog)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final authProvider = context.read<AuthProvider>();
              final growthLogProvider = context.read<GrowthLogProvider>();
              final success = await growthLogProvider.deleteGrowthLog(
                authProvider.token!,
                widget.plantId,
                log.id.toString(),
              );
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Log pertumbuhan berhasil dihapus')),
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
