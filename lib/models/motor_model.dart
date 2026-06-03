// lib/models/motor_model.dart

import 'part_model.dart';

class MotorModel {
  String nama;
  String platNomor;
  int kmSekarang;
  List<PartModel> parts;

  MotorModel({
    required this.nama,
    required this.platNomor,
    required this.kmSekarang,
    required this.parts,
  });

  int get jumlahPerluGanti =>
      parts.where((p) => p.perluGanti(kmSekarang)).length;

  int get jumlahAman => parts.where((p) => !p.perluGanti(kmSekarang)).length;
}
