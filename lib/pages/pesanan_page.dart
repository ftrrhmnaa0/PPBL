
import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/pesanan.dart';

class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  late Future<List<Pesanan>> daftarPesanan;

  @override
  void initState() {
    super.initState();
    daftarPesanan =
        DatabaseHelper.instance.ambilSemuaPesanan();
  }

  void muatUlangData() {
    setState(() {
      daftarPesanan =
          DatabaseHelper.instance.ambilSemuaPesanan();
    });
  }

  Future<void> ubahData(Pesanan pesanan) async {
    final controller = TextEditingController(
      text: pesanan.totalItem.toString(),
    );

    final jumlahBaru = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Ubah Jumlah Item'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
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
                  int.tryParse(controller.text),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );

    if (jumlahBaru != null && jumlahBaru > 0) {
      await DatabaseHelper.instance.ubahPesanan(
        Pesanan(
          id: pesanan.id,
          ringkasanItem: pesanan.ringkasanItem,
          totalItem: jumlahBaru,
          totalHarga: pesanan.totalHarga,
          tanggal: pesanan.tanggal,
        ),
      );

      if (!mounted) return;
      muatUlangData();
    }
  }

  Future<void> hapusData(Pesanan pesanan) async {
    await DatabaseHelper.instance.hapusPesanan(pesanan.id!);

    if (!mounted) return;
    muatUlangData();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pesanan berhasil dihapus.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
      ),

      body: FutureBuilder<List<Pesanan>>(
        future: daftarPesanan,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Gagal mengambil data pesanan:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final daftar = snapshot.data ?? [];

          if (daftar.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat pesanan.'),
            );
          }

          return ListView.builder(
            itemCount: daftar.length,
            itemBuilder: (context, index) {
              final pesanan = daftar[index];

              return Dismissible(
                key: Key(pesanan.id.toString()),
                direction: DismissDirection.endToStart,

                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Colors.red,
                  child: const Icon(
                    Icons.delete,
                    color: Colors.white,
                  ),
                ),

                onDismissed: (direction) {
                  hapusData(pesanan);
                },

                child: ListTile(
                  title: Text(pesanan.ringkasanItem),
                  subtitle: Text(
                    '${pesanan.totalItem} item • ${pesanan.tanggal}',
                  ),
                  trailing: Text(
                    'Rp${pesanan.totalHarga}',
                  ),
                  onTap: () => ubahData(pesanan),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
