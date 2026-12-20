
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/cart_cubit.dart';
import '../models/produk.dart';
import '../models/pesanan.dart';
import '../db/database_helper.dart';
import 'pesanan_page.dart';

class KeranjangPage extends StatelessWidget {
  const KeranjangPage({super.key});

  Future<void> checkout(
    BuildContext context,
    List<ItemKeranjang> daftarItem,
    int totalItem,
    int totalHarga,
  ) async {
    if (daftarItem.isEmpty) return;

    try {
      final ringkasan = daftarItem
          .map((item) => item.produk.nama)
          .join(', ');

      final pesanan = Pesanan(
        ringkasanItem: ringkasan,
        totalItem: totalItem,
        totalHarga: totalHarga,
        tanggal: DateTime.now().toString(),
      );

      // Simpan pesanan ke SQLite
      final idPesanan =
          await DatabaseHelper.instance.tambahPesanan(pesanan);

      if (idPesanan > 0) {
        // Kosongkan keranjang setelah data berhasil disimpan
        context.read<CartCubit>().kosongkan();

        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Pesanan berhasil disimpan. ID: $idPesanan',
            ),
          ),
        );
      } else {
        throw Exception('Data pesanan gagal disimpan.');
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pesanan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Keranjang'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Riwayat Pesanan',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const PesananPage(),
                ),
              );
            },
          ),
        ],
      ),

      body: BlocBuilder<CartCubit, List<ItemKeranjang>>(
        builder: (context, daftarItem) {
          final totalItem = daftarItem.fold<int>(
            0,
            (total, item) => total + item.jumlah,
          );

          final totalHarga = daftarItem.fold<int>(
            0,
            (total, item) => total + item.subtotal,
          );

          if (daftarItem.isEmpty) {
            return const Center(
              child: Text('Keranjang masih kosong.'),
            );
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: daftarItem.length,
                  itemBuilder: (context, index) {
                    final item = daftarItem[index];

                    return ListTile(
                      title: Text(item.produk.nama),
                      subtitle: Text(
                        '${item.jumlah} x Rp${item.produk.harga}',
                      ),
                      trailing: Text(
                        'Rp${item.subtotal}',
                      ),
                    );
                  },
                ),
              ),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('$totalItem item'),

                    const SizedBox(height: 8),

                    Text(
                      'Total Harga: Rp$totalHarga',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge,
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              context
                                  .read<CartCubit>()
                                  .kosongkan();
                            },
                            child: const Text('Kosongkan'),
                          ),
                        ),

                        const SizedBox(width: 8),

                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              checkout(
                                context,
                                daftarItem,
                                totalItem,
                                totalHarga,
                              );
                            },
                            child: const Text('Checkout'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
