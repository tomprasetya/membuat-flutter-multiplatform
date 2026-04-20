/// Model data log pertumbuhan tanaman.
class GrowthLogModel {
  final int id;
  final int plantId;
  final double? tinggi;
  final String? kondisiDaun;
  final String? kondisiBatang;
  final String? kondisiAkar;
  final String? catatan;
  final String? fotoUrl;
  final String tanggalLog;
  final String? createdAt;

  const GrowthLogModel({
    required this.id,
    required this.plantId,
    this.tinggi,
    this.kondisiDaun,
    this.kondisiBatang,
    this.kondisiAkar,
    this.catatan,
    this.fotoUrl,
    required this.tanggalLog,
    this.createdAt,
  });

  factory GrowthLogModel.fromJson(Map<String, dynamic> json) {
    return GrowthLogModel(
      id: json['id'] as int,
      plantId: json['plant_id'] as int,
      tinggi: json['tinggi']?.toDouble(),
      kondisiDaun: json['kondisi_daun'] as String?,
      kondisiBatang: json['kondisi_batang'] as String?,
      kondisiAkar: json['kondisi_akar'] as String?,
      catatan: json['catatan'] as String?,
      fotoUrl: json['foto_url'] as String?,
      tanggalLog: json['tanggal_log'] as String,
      createdAt: json['created_at'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'plant_id': plantId,
      'tinggi': tinggi,
      'kondisi_daun': kondisiDaun,
      'kondisi_batang': kondisiBatang,
      'kondisi_akar': kondisiAkar,
      'catatan': catatan,
      'foto_url': fotoUrl,
      'tanggal_log': tanggalLog,
      'created_at': createdAt,
    };
  }

  GrowthLogModel copyWith({
    int? id,
    int? plantId,
    double? tinggi,
    String? kondisiDaun,
    String? kondisiBatang,
    String? kondisiAkar,
    String? catatan,
    String? fotoUrl,
    String? tanggalLog,
    String? createdAt,
  }) {
    return GrowthLogModel(
      id: id ?? this.id,
      plantId: plantId ?? this.plantId,
      tinggi: tinggi ?? this.tinggi,
      kondisiDaun: kondisiDaun ?? this.kondisiDaun,
      kondisiBatang: kondisiBatang ?? this.kondisiBatang,
      kondisiAkar: kondisiAkar ?? this.kondisiAkar,
      catatan: catatan ?? this.catatan,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      tanggalLog: tanggalLog ?? this.tanggalLog,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
