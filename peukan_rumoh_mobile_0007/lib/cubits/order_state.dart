import '../models/order.dart';

class OrderState {
  final List<Order> orders;
  final bool isLoading;
  final bool isSaving;
  final String? message;
  final bool isError;

  const OrderState({
    this.orders = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.message,
    this.isError = false,
  });
}