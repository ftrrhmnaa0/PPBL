
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../helpers/pengaturan_helper.dart';

import '../cubit/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  String jenisSensor = 'Ketinggian Air';
  final nilaiController = TextEditingController();
  final lokasiController = TextEditingController();

  @override
  void dispose() {
    nilaiController.dispose();
    lokasiController.dispose();
    super.dispose();
  }

  Future<String> hitungStatus(PembacaanSensor sensor) async {
    String kunciWaspada = '';
    String kunciSiaga = '';

    if (sensor.jenisSensor == 'Ketinggian Air') {
      kunciWaspada = PengaturanHelper.kunciWaspadaAir;
      kunciSiaga = PengaturanHelper.kunciSiagaAir;
    } else if (sensor.jenisSensor == 'Pergeseran Tanah') {
      kunciWaspada = PengaturanHelper.kunciWaspadaTanah;
      kunciSiaga = PengaturanHelper.kunciSiagaTanah;
    } else {
      kunciWaspada = PengaturanHelper.kunciWaspadaHujan;
      kunciSiaga = PengaturanHelper.kunciSiagaHujan;
    }

    final batasWaspada =
        await PengaturanHelper.ambilNilai(kunciWaspada, 50);

    final batasSiaga =
        await PengaturanHelper.ambilNilai(kunciSiaga, 100);

    if (sensor.nilai >= batasSiaga) {
      return 'Siaga';
    } else if (sensor.nilai >= batasWaspada) {
      return 'Waspada';
    }

    return 'Aman';
  }

  Future<void> simpanSensor() async {
    final nilai = double.tryParse(nilaiController.text);

    if (nilai == null || lokasiController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi nilai dan lokasi sensor terlebih dahulu.'),
        ),
      );
      return;
    }

    final sensor = PembacaanSensor(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      jenisSensor: jenisSensor,
      nilai: nilai,
      lokasiPos: lokasiController.text,
      waktu: DateTime.now().toString(),
    );

    await context.read<SensorCubit>().tambahSensor(sensor);

    nilaiController.clear();
    lokasiController.clear();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembacaan sensor berhasil disimpan.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Sensor'),
        actions: [
          BlocBuilder<SensorCubit, List<PembacaanSensor>>(
            builder: (context, data) {
              if (data.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text('Aman'),
                );
              }

              return FutureBuilder<String>(
                future: hitungStatus(data.first),
                builder: (context, snapshot) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      snapshot.data ?? 'Memuat...',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Input Pembacaan Sensor',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              value: jenisSensor,
              decoration: const InputDecoration(
                labelText: 'Jenis Sensor',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Ketinggian Air',
                  child: Text('Ketinggian Air'),
                ),
                DropdownMenuItem(
                  value: 'Pergeseran Tanah',
                  child: Text('Pergeseran Tanah'),
                ),
                DropdownMenuItem(
                  value: 'Curah Hujan',
                  child: Text('Curah Hujan'),
                ),
              ],
              onChanged: (nilai) {
                if (nilai != null) {
                  setState(() {
                    jenisSensor = nilai;
                  });
                }
              },
            ),

            const SizedBox(height: 12),

            TextField(
              controller: nilaiController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Nilai Sensor',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: lokasiController,
              decoration: const InputDecoration(
                labelText: 'Lokasi Pos',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: simpanSensor,
                child: const Text('Simpan Pembacaan'),
              ),
            ),

            const SizedBox(height: 20),

            BlocBuilder<SensorCubit, List<PembacaanSensor>>(
              builder: (context, data) {
                if (data.isEmpty) {
                  return const Text(
                    'Belum ada pembacaan sensor.',
                  );
                }

                final terbaru = data.first;

                return Card(
                  child: ListTile(
                    title: Text(terbaru.jenisSensor),
                    subtitle: Text(terbaru.lokasiPos),
                    trailing: Text(
                      terbaru.nilai.toString(),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
