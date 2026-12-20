import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubits/product_cubit.dart';

import '../models/product.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/order_cubit.dart';
import 'product_form_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthCubit>().state.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
        actions: [
          if (user != null)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductFormPage(
                      product: product,
                    ),
                  ),
                );
              },
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(product.description),
            Text('Harga: Rp ${product.price}'),
            Text('Stok: ${product.stock}'),
            const SizedBox(height: 20),
            if (user != null)
              ElevatedButton(
                onPressed: () async {
                  final success = await context
                      .read<ProductCubit>()
                      .deleteProduct(product.id);

                  if (context.mounted && success) {
                    Navigator.pop(context);
                  }
                },
                child: const Text('Hapus Produk'),
              ),
            if (user != null)
              ElevatedButton(
                onPressed: () async {
                  final success = await context
                      .read<OrderCubit>()
                      .createOrder(product.id, 1);

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Pesanan berhasil dibuat'
                              : 'Pesanan gagal dibuat',
                        ),
                      ),
                    );
                  }
                },
                child: const Text('Pesan Produk'),
              ),
          ],
        ),
      ),
    );
  }
}