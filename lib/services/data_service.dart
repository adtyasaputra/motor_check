// lib/services/data_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/motor_model.dart';
import '../models/part_model.dart';

class DataService {
  static const _keyKm = 'km_sekarang';
  static const _keyNamaMotor = 'nama_motor';
  static const _keyPlatNomor = 'plat_nomor';
  static const _keyParts = 'parts_data';

  /// Daftar part default dengan interval servis (km)
  static List<PartModel> defaultParts() => [
        PartModel(
            id: 'oli_mesin',
            nama: 'Oli Mesin',
            ikon: '🛢️',
            intervalKm: 2000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'filter_oli',
            nama: 'Filter Oli Mesin',
            ikon: '🔩',
            intervalKm: 4000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'ban',
            nama: 'Ban',
            ikon: '🔵',
            intervalKm: 20000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'filter_udara',
            nama: 'Filter Udara',
            ikon: '💨',
            intervalKm: 8000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'cairan_pendingin',
            nama: 'Cairan Pendingin',
            ikon: '🌡️',
            intervalKm: 12000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'busi',
            nama: 'Busi',
            ikon: '⚡',
            intervalKm: 8000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'oli_transmisi',
            nama: 'Oli Transmisi',
            ikon: '⚙️',
            intervalKm: 8000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'cairan_rem',
            nama: 'Cairan Rem',
            ikon: '🔴',
            intervalKm: 10000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'kampas_rem',
            nama: 'Kampas Rem',
            ikon: '🛑',
            intervalKm: 15000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'minyak_rem',
            nama: 'Minyak Rem',
            ikon: '💧',
            intervalKm: 10000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'aki',
            nama: 'Aki',
            ikon: '🔋',
            intervalKm: 24000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'vbelt',
            nama: 'V-Belt',
            ikon: '🔗',
            intervalKm: 20000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'roller_cvt',
            nama: 'Roller CVT',
            ikon: '🔘',
            intervalKm: 16000,
            kmTerakhirGanti: 0),
        PartModel(
            id: 'oli_shockbreaker',
            nama: 'Oli Shockbreaker',
            ikon: '🏍️',
            intervalKm: 20000,
            kmTerakhirGanti: 0),
      ];

  Future<MotorModel> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final km = prefs.getInt(_keyKm) ?? 0;
    final nama = prefs.getString(_keyNamaMotor) ?? 'Motor Saya';
    final plat = prefs.getString(_keyPlatNomor) ?? '-';

    final parts = defaultParts();
    final rawParts = prefs.getString(_keyParts);
    if (rawParts != null) {
      final Map<String, dynamic> savedParts = jsonDecode(rawParts);
      for (final part in parts) {
        if (savedParts.containsKey(part.id)) {
          part.fromJson(savedParts[part.id]);
        }
      }
    }

    return MotorModel(
      nama: nama,
      platNomor: plat,
      kmSekarang: km,
      parts: parts,
    );
  }

  Future<void> saveKm(int km) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyKm, km);
  }

  Future<void> saveInfoMotor(String nama, String plat) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyNamaMotor, nama);
    await prefs.setString(_keyPlatNomor, plat);
  }

  Future<void> saveParts(List<PartModel> parts) async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> data = {};
    for (final part in parts) {
      data[part.id] = part.toJson();
    }
    await prefs.setString(_keyParts, jsonEncode(data));
  }

  Future<void> tandaiSudahGanti(PartModel part, int kmSekarang,
      {String? catatan}) async {
    part.kmTerakhirGanti = kmSekarang;
    part.riwayat.insert(
      0,
      RiwayatGanti(
        kmSaatGanti: kmSekarang,
        tanggal: DateTime.now(),
        catatan: catatan,
      ),
    );
  }
}
