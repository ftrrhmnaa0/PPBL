
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';

class RiwayatSensorPage extends StatelessWidget {
  const RiwayatSensorPage({super.key});

  Future<void> ubahNilai(
    BuildContext context,
    PembacaanSensor sensor,
  ) async {
    final controller = TextEditingController(
      text: sensor.nilai.toString(),
    );

    final nilaiBaru = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Koreksi Nilai Sensor'),
          content: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration: const InputDecoration(
              labelText: 'Nilai baru',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  double.tryParse(controller.text),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (nilaiBaru != null) {
      await context.read<SensorCubit>().ubahSensor(
            sensor,
            nilaiBaru,
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Sensor'),
      ),
      body: BlocBuilder<SensorCubit, List<PembacaanSensor>>(
        builder: (context, daftar) {
          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat sensor.'),
            );
          }

          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final sensor = daftar[index];

              return Dismissible(
                key: ValueKey(sensor.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (_) {
                  context.read<SensorCubit>().hapusSensor(sensor);
                },
                child: ListTile(
                  title: Text(sensor.jenisSensor),
                  subtitle: Text(
                    'Lokasi: ${sensor.lokasiPos}\n'
                    'Waktu: ${sensor.waktu}',
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        sensor.nilai.toString(),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          ubahNilai(context, sensor);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
