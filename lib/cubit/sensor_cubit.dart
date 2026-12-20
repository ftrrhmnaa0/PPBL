
import 'package:flutter_bloc/flutter_bloc.dart';

import '../helpers/hive_helper.dart';
import '../models/pembacaan_sensor.dart';

class SensorCubit extends Cubit<List<PembacaanSensor>> {
  SensorCubit() : super([]);

  Future<void> muatData() async {
    final data = HiveHelper.box.values.toList();

    data.sort((a, b) => b.waktu.compareTo(a.waktu));

    emit(data);
  }

  Future<void> tambahSensor(PembacaanSensor sensor) async {
    await HiveHelper.box.put(sensor.id, sensor);
    await muatData();
  }

  Future<void> ubahSensor(
    PembacaanSensor sensor,
    double nilaiBaru,
  ) async {
    sensor.nilai = nilaiBaru;
    await sensor.save();
    await muatData();
  }

  Future<void> hapusSensor(PembacaanSensor sensor) async {
    await sensor.delete();
    await muatData();
  }
}
