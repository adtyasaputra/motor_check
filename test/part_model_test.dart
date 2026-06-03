// test/part_model_test.dart

import 'package:flutter_test/flutter_test.dart';
import 'package:motor_check/models/part_model.dart';

void main() {
  group('PartModel - perluGanti()', () {
    test('belum perlu ganti jika km belum mencapai interval', () {
      final part = PartModel(
        id: 'oli_mesin',
        nama: 'Oli Mesin',
        ikon: '🛢️',
        intervalKm: 2000,
        kmTerakhirGanti: 0,
      );
      expect(part.perluGanti(1999), isFalse);
    });

    test('perlu ganti tepat saat mencapai interval', () {
      final part = PartModel(
        id: 'oli_mesin',
        nama: 'Oli Mesin',
        ikon: '🛢️',
        intervalKm: 2000,
        kmTerakhirGanti: 0,
      );
      expect(part.perluGanti(2000), isTrue);
    });

    test('perlu ganti jika sudah melewati interval', () {
      final part = PartModel(
        id: 'oli_mesin',
        nama: 'Oli Mesin',
        ikon: '🛢️',
        intervalKm: 2000,
        kmTerakhirGanti: 5000,
      );
      expect(part.perluGanti(8000), isTrue);
    });

    test('tidak perlu ganti jika baru saja diganti', () {
      final part = PartModel(
        id: 'oli_mesin',
        nama: 'Oli Mesin',
        ikon: '🛢️',
        intervalKm: 2000,
        kmTerakhirGanti: 10000,
      );
      expect(part.perluGanti(10001), isFalse);
    });
  });

  group('PartModel - sisaKm()', () {
    test('sisa km dihitung dengan benar', () {
      final part = PartModel(
        id: 'oli_mesin',
        nama: 'Oli Mesin',
        ikon: '🛢️',
        intervalKm: 2000,
        kmTerakhirGanti: 0,
      );
      expect(part.sisaKm(500), equals(1500));
    });

    test('sisa km adalah 0 jika sudah melewati interval', () {
      final part = PartModel(
        id: 'oli_mesin',
        nama: 'Oli Mesin',
        ikon: '🛢️',
        intervalKm: 2000,
        kmTerakhirGanti: 0,
      );
      expect(part.sisaKm(3000), equals(0));
    });
  });

  group('PartModel - persentasePakai()', () {
    test('persentase 0 saat baru diganti', () {
      final part = PartModel(
        id: 'busi',
        nama: 'Busi',
        ikon: '⚡',
        intervalKm: 8000,
        kmTerakhirGanti: 0,
      );
      expect(part.persentasePakai(0), equals(0.0));
    });

    test('persentase 0.5 saat setengah interval', () {
      final part = PartModel(
        id: 'busi',
        nama: 'Busi',
        ikon: '⚡',
        intervalKm: 8000,
        kmTerakhirGanti: 0,
      );
      expect(part.persentasePakai(4000), equals(0.5));
    });

    test('persentase maksimal 1.0 meski melewati interval', () {
      final part = PartModel(
        id: 'busi',
        nama: 'Busi',
        ikon: '⚡',
        intervalKm: 8000,
        kmTerakhirGanti: 0,
      );
      expect(part.persentasePakai(20000), equals(1.0));
    });
  });

  group('RiwayatGanti - serialisasi', () {
    test('toJson dan fromJson konsisten', () {
      final tanggal = DateTime(2024, 6, 1);
      final r = RiwayatGanti(
          kmSaatGanti: 12000, tanggal: tanggal, catatan: 'Ganti di bengkel X');
      final json = r.toJson();
      final r2 = RiwayatGanti.fromJson(json);

      expect(r2.kmSaatGanti, equals(12000));
      expect(r2.tanggal, equals(tanggal));
      expect(r2.catatan, equals('Ganti di bengkel X'));
    });
  });
}
