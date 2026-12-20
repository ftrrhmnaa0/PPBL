
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/sensor_cubit.dart';
import '../models/pembacaan_sensor.dart';
import '../widgets/sensor_card.dart';
import 'riwayat_sensor_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<SensorCubit>().muatData();
  }

  Future<void> _tambahSensor() async {
    String jenisSensor = 'ketinggian_air';

    final nilaiController = TextEditingController();
    final lokasiController = TextEditingController();

    final formKey = GlobalKey<FormState>();

    final hasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Tambah Pembacaan Sensor'),
              content: Form(
                key: formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: jenisSensor,
                        decoration: const InputDecoration(
                          labelText: 'Jenis Sensor',
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'ketinggian_air',
                            child: Text('Ketinggian Air'),
                          ),
                          DropdownMenuItem(
                            value: 'pergeseran_tanah',
                            child: Text('Pergeseran Tanah'),
                          ),
                          DropdownMenuItem(
                            value: 'curah_hujan',
                            child: Text('Curah Hujan'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              jenisSensor = value;
                            });
                          }
                        },
                      ),
                      TextFormField(
                        controller: nilaiController,
                        keyboardType:
                            const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Nilai Pembacaan',
                        ),
                        validator: (value) {
                          if (value == null ||
                              double.tryParse(value) == null) {
                            return 'Masukkan nilai angka';
                          }

                          if (double.parse(value) < 0) {
                            return 'Nilai tidak boleh negatif';
                          }

                          return null;
                        },
                      ),
                      TextFormField(
                        controller: lokasiController,
                        decoration: const InputDecoration(
                          labelText: 'Lokasi Pos',
                        ),
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Lokasi harus diisi';
                          }

                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      Navigator.pop(dialogContext, true);
                    }
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == true) {
      final pembacaan = PembacaanSensor(
        jenisSensor: jenisSensor,
        nilai: double.parse(nilaiController.text),
        lokasiPos: lokasiController.text.trim(),
        waktu: DateTime.now().toIso8601String(),
      );

      await context.read<SensorCubit>().tambahData(pembacaan);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembacaan sensor berhasil disimpan.'),
        ),
      );
    }

    nilaiController.dispose();
    lokasiController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AIoT Peringatan Dini'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: 'Riwayat Sensor',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const RiwayatSensorPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<SensorCubit, List<PembacaanSensor>>(
        builder: (context, daftar) {
          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada pembacaan sensor.'),
            );
          }

          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              return SensorCard(
                pembacaan: daftar[index],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambahSensor,
        child: const Icon(Icons.add),
      ),
    );
  }
}
