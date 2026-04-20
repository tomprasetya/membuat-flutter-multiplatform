/// Model data tanaman.
class PlantModel {
  final String id;
  final String namaTanaman;
  final String jenis;
  final String tanggalTanam;
  final String status;
  final String? fotoUrl;
  final String? createdAt;
  final String? updatedAt;

  const PlantModel({
    required this.id,
    required this.namaTanaman,
    required this.jenis,
    required this.tanggalTanam,
    required this.status,
    this.fotoUrl,
    this.createdAt,
    this.updatedAt,
  });

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: json['id']?.toString() ?? '',
      namaTanaman: json['nama_tanaman'] ?? json['namaTanaman'] ?? '',
      jenis: json['jenis'] ?? '',
      tanggalTanam: json['tanggal_tanam'] ?? json['tanggalTanam'] ?? '',
      status: json['status'] ?? 'aktif',
      fotoUrl: json['foto_url'] ?? json['fotoUrl'] ?? json['photo_url'],
      createdAt: json['created_at'] ?? json['createdAt'],
      updatedAt: json['updated_at'] ?? json['updatedAt'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_tanaman': namaTanaman,
      'jenis': jenis,
      'tanggal_tanam': tanggalTanam,
      'status': status,
      'foto_url': fotoUrl,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  PlantModel copyWith({
    String? id,
    String? namaTanaman,
    String? jenis,
    String? tanggalTanam,
    String? status,
    String? fotoUrl,
    String? createdAt,
    String? updatedAt,
  }) {
    return PlantModel(
      id: id ?? this.id,
      namaTanaman: namaTanaman ?? this.namaTanaman,
      jenis: jenis ?? this.jenis,
      tanggalTanam: tanggalTanam ?? this.tanggalTanam,
      status: status ?? this.status,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
