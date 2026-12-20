import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/order_cubit.dart';
import '../cubits/order_state.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  @override
  void initState() {
    super.initState();
    context.read<OrderCubit>().loadOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pesanan Saya'),
      ),
      body: BlocBuilder<OrderCubit, OrderState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (state.orders.isEmpty) {
            return const Center(
              child: Text('Belum ada pesanan'),
            );
          }

          return ListView.builder(
            itemCount: state.orders.length,
            itemBuilder: (context, index) {
              final order = state.orders[index];

              return Card(
                child: ListTile(
                  title: Text('Pesanan #${order.id}'),
                  subtitle: Text(
                    'Produk ID: ${order.productId}\n'
                    'Jumlah: ${order.jumlah}\n'
                    'Total: Rp ${order.totalHarga}\n'
                    'Status: ${order.status}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () {
                      context.read<OrderCubit>()
                          .deleteOrder(order.id);
                    },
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