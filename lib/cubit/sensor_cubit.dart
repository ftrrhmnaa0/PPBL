import 'package:flutter_bloc/flutter_bloc.dart';

import '../db/database_helper.dart';
import '../models/pembacaan_sensor.dart';

class SensorCubit extends Cubit<List<PembacaanSensor>> {
  SensorCubit() : super([]);

  Future<void> muatData() async {
    final data =
        await DatabaseHelper.instance.ambilSemuaPembacaan();

    emit(data);
  }

  Future<void> tambahData(
    PembacaanSensor pembacaan,
  ) async {
    await DatabaseHelper.instance
        .tambahPembacaan(pembacaan);

    await muatData();
  }

  Future<void> ubahData(
    int id,
    double nilaiBaru,
  ) async {
    await DatabaseHelper.instance
        .ubahPembacaan(id, nilaiBaru);

    await muatData();
  }

  Future<void> hapusData(int id) async {
    await DatabaseHelper.instance
        .hapusPembacaan(id);

    await muatData();
  }
}
