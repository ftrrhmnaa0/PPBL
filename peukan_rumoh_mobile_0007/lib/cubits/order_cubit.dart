
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/order.dart';
import '../services/api_service.dart';
import 'order_state.dart';

class OrderCubit extends Cubit<OrderState> {
  final ApiService api;

  OrderCubit(this.api) : super(const OrderState());

  // MENAMPILKAN PESANAN
  Future<void> loadOrders() async {
    emit(OrderState(
      orders: state.orders,
      isLoading: true,
    ));

    try {
      final orders = await api.getOrders();

      emit(OrderState(
        orders: orders,
      ));
    } on ApiException catch (e) {
      emit(OrderState(
        orders: state.orders,
        message: e.message,
        isError: true,
      ));
    }
  }

  // MEMBUAT PESANAN
  Future<bool> createOrder(
    int productId,
    int quantity,
  ) async {
    emit(OrderState(
      orders: state.orders,
      isSaving: true,
    ));

    try {
      final order = await api.createOrder(
        productId,
        quantity,
      );

      emit(OrderState(
        orders: [order, ...state.orders],
        message: 'Pesanan berhasil dibuat',
      ));

      return true;
    } on ApiException catch (e) {
      emit(OrderState(
        orders: state.orders,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }

  // MENGUBAH PESANAN
  Future<bool> updateOrder(int id, String status) async {
    emit(OrderState(
      orders: state.orders,
      isSaving: true,
    ));

    try {
      final updated = await api.updateOrder(id, status);

      final orders = state.orders.map((order) {
        return order.id == id ? updated : order;
      }).toList();

      emit(OrderState(
        orders: orders,
        message: 'Pesanan berhasil diubah',
      ));

      return true;
    } on ApiException catch (e) {
      emit(OrderState(
        orders: state.orders,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }

  // MENGHAPUS PESANAN
  Future<bool> deleteOrder(int id) async {
    emit(OrderState(
      orders: state.orders,
      isSaving: true,
    ));

    try {
      await api.deleteOrder(id);

      final orders = state.orders
          .where((order) => order.id != id)
          .toList();

      emit(OrderState(
        orders: orders,
        message: 'Pesanan berhasil dihapus',
      ));

      return true;
    } on ApiException catch (e) {
      emit(OrderState(
        orders: state.orders,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }
}
