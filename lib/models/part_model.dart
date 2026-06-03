// lib/models/part_model.dart

class PartModel {
  final String id;
  final String nama;
  final String ikon;
  final int intervalKm; // ganti setiap X km
  int kmTerakhirGanti;
  List<RiwayatGanti> riwayat;

  PartModel({
    required this.id,
    required this.nama,
    required this.ikon,
    required this.intervalKm,
    required this.kmTerakhirGanti,
    List<RiwayatGanti>? riwayat,
  }) : riwayat = riwayat ?? [];

  /// Sisa km sebelum harus ganti
  int sisaKm(int kmSekarang) {
    final sisa = intervalKm - (kmSekarang - kmTerakhirGanti);
    return sisa < 0 ? 0 : sisa;
  }

  /// Apakah sudah waktunya ganti?
  bool perluGanti(int kmSekarang) {
    return (kmSekarang - kmTerakhirGanti) >= intervalKm;
  }

  /// Persentase pemakaian (0.0 - 1.0)
  double persentasePakai(int kmSekarang) {
    final pakai = (kmSekarang - kmTerakhirGanti) / intervalKm;
    return pakai.clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'kmTerakhirGanti': kmTerakhirGanti,
    'riwayat': riwayat.map((r) => r.toJson()).toList(),
  };

  void fromJson(Map<String, dynamic> json) {
    kmTerakhirGanti = json['kmTerakhirGanti'] ?? 0;
    riwayat = (json['riwayat'] as List<dynamic>? ?? [])
        .map((r) => RiwayatGanti.fromJson(r))
        .toList();
  }
}

class RiwayatGanti {
  final int kmSaatGanti;
  final DateTime tanggal;
  final String? catatan;

  RiwayatGanti({
    required this.kmSaatGanti,
    required this.tanggal,
    this.catatan,
  });

  Map<String, dynamic> toJson() => {
    'kmSaatGanti': kmSaatGanti,
    'tanggal': tanggal.toIso8601String(),
    'catatan': catatan,
  };

  factory RiwayatGanti.fromJson(Map<String, dynamic> json) => RiwayatGanti(
    kmSaatGanti: json['kmSaatGanti'],
    tanggal: DateTime.parse(json['tanggal']),
    catatan: json['catatan'],
  );
}
