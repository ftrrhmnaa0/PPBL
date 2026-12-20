import '../models/product.dart';

class ProductState {
  final List<Product> products;
  final bool isLoading;
  final bool isSaving;
  final String? message;
  final String? errorText;
  final bool isError;

  const ProductState({
    this.products = const [],
    this.isLoading = false,
    this.isSaving = false,
    this.message,
    this.errorText,
    this.isError = false,
  });
}