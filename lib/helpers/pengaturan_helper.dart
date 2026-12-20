import 'package:shared_preferences/shared_preferences.dart';

class PengaturanHelper {
  PengaturanHelper._();

  static const String kunciWaspadaAir = 'waspada_air';
  static const String kunciSiagaAir = 'siaga_air';

  static const String kunciWaspadaTanah = 'waspada_tanah';
  static const String kunciSiagaTanah = 'siaga_tanah';

  static const String kunciWaspadaHujan = 'waspada_hujan';
  static const String kunciSiagaHujan = 'siaga_hujan';

  static Future<double> ambilNilai(
    String kunci,
    double nilaiAwal,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(kunci) ?? nilaiAwal;
  }

  static Future<void> simpanNilai(
    String kunci,
    double nilai,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(kunci, nilai);
  }

  static Future<void> simpanAmbangBatas({
    required double waspadaAir,
    required double siagaAir,
    required double waspadaTanah,
    required double siagaTanah,
    required double waspadaHujan,
    required double siagaHujan,
  }) async {
    await simpanNilai(kunciWaspadaAir, waspadaAir);
    await simpanNilai(kunciSiagaAir, siagaAir);

    await simpanNilai(kunciWaspadaTanah, waspadaTanah);
    await simpanNilai(kunciSiagaTanah, siagaTanah);

    await simpanNilai(kunciWaspadaHujan, waspadaHujan);
    await simpanNilai(kunciSiagaHujan, siagaHujan);
  }
}
