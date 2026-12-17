import 'package:flutter_test/flutter_test.dart';
import 'package:manajemen_kos/models/periode.dart';
import 'package:manajemen_kos/services/validasi.dart';

void main() {
  test('nomor HP diubah ke format WhatsApp', () {
    expect(Validasi.nomorInternasional('0812 3456 7001'), '6281234567001');
    expect(Validasi.nomorInternasional('+62 812-3456-7001'), '6281234567001');
  });

  test('nomor HP yang salah ditolak', () {
    for (final salah in ['', '12345', '0361 123456', '0812abc45678']) {
      expect(Validasi.nomorHp(salah), isNotNull, reason: salah);
    }
  });

  test('harga sewa harus lebih dari nol', () {
    expect(Validasi.hargaSewa('1.000.000'), isNull);
    expect(Validasi.hargaSewa('0'), isNotNull);
    expect(Validasi.hargaSewa(''), isNotNull);
  });

  test('nama wajib diisi dan minimal 3 huruf', () {
    expect(Validasi.nama('   '), 'Nama wajib diisi.');
    expect(Validasi.nama('Al'), isNotNull);
    expect(Validasi.nama('Ayu'), isNull);
  });

  test('periode bisa melewati pergantian tahun', () {
    expect(const Periode(2026, 12).geser(1), const Periode(2027, 1));
    expect(const Periode(2027, 1).geser(-1), Periode.parse('2026-12'));
    expect(const Periode(2026, 2).hariTerakhir, DateTime(2026, 2, 28));
  });
}
