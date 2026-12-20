
import 'package:hive_flutter/hive_flutter.dart';
import '../models/pembacaan_sensor.dart';

class HiveHelper {
  HiveHelper._();

  static const String namaBoxSensor = 'pembacaanSensorBox';

  static Future<void> init() async {
    await Hive.initFlutter();

    Hive.registerAdapter(PembacaanSensorAdapter());

    await Hive.openBox<PembacaanSensor>(namaBoxSensor);
  }

  static Box<PembacaanSensor> get box {
    return Hive.box<PembacaanSensor>(namaBoxSensor);
  }
}
