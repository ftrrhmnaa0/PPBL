
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/pembacaan_sensor.dart';

class RiwayatSensorPage extends StatefulWidget {
  const RiwayatSensorPage({super.key});

  @override
  State<RiwayatSensorPage> createState() =>
      _RiwayatSensorPageState();
}

class _RiwayatSensorPageState
    extends State<RiwayatSensorPage> {
  late Future<List<PembacaanSensor>> _daftarPembacaan;

  @override
  void initState() {
    super.initState();
    _muatUlangData();
  }

  void _muatUlangData() {
    _daftarPembacaan =
        DatabaseHelper.instance.ambilSemuaPembacaan();
  }

  void _refresh() {
    setState(() {
      _muatUlangData();
    });
  }

  String _statusKeseluruhan(
    List<PembacaanSensor> daftar,
  ) {
    final Map<String, PembacaanSensor> terbaru = {};

    for (final data in daftar) {
      terbaru.putIfAbsent(data.jenisSensor, () => data);
    }

    if (terbaru.values.any((data) => data.status == 'Siaga')) {
      return 'Siaga';
    }

    if (terbaru.values.any((data) => data.status == 'Waspada')) {
      return 'Waspada';
    }

    return 'Aman';
  }

  Future<void> _ubahNilai(
    PembacaanSensor pembacaan,
  ) async {
    final controller = TextEditingController(
      text: pembacaan.nilai.toString(),
    );

    final nilaiBaru = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Koreksi Pembacaan Sensor'),
          content: TextField(
            controller: controller,
            keyboardType:
                const TextInputType.numberWithOptions(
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
            ElevatedButton(
              onPressed: () {
                final nilai = double.tryParse(controller.text);

                if (nilai != null && nilai >= 0) {
                  Navigator.pop(context, nilai);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (nilaiBaru != null && pembacaan.id != null) {
      await DatabaseHelper.instance.ubahPembacaan(
        pembacaan.id!,
        nilaiBaru,
      );

      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Sensor'),
        actions: [
          FutureBuilder<List<PembacaanSensor>>(
            future: _daftarPembacaan,
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                );
              }

              final status = _statusKeseluruhan(
                snapshot.data!,
              );

              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(
                  child: Text(
                    status,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: status == 'Aman'
                          ? Colors.green
                          : status == 'Waspada'
                              ? Colors.orange
                              : Colors.red,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<PembacaanSensor>>(
        future: _daftarPembacaan,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text('Gagal memuat riwayat sensor.'),
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat sensor.'),
            );
          }

          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final data = daftar[index];

              return Dismissible(
                key: ValueKey(data.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),
                onDismissed: (direction) async {
                  await DatabaseHelper.instance
                      .hapusPembacaan(data.id!);

                  _refresh();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Data sensor berhasil dihapus.'),
                    ),
                  );
                },
                child: ListTile(
                  leading: const Icon(Icons.sensors),
                  title: Text(data.namaSensor),
                  subtitle: Text(
                    '${data.lokasiPos}\n'
                    '${data.waktu}',
                  ),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${data.nilai} ${data.satuan}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        data.status,
                        style: TextStyle(
                          color: data.status == 'Aman'
                              ? Colors.green
                              : data.status == 'Waspada'
                                  ? Colors.orange
                                  : Colors.red,
                        ),
                      ),
                    ],
                  ),
                  onTap: () => _ubahNilai(data),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
