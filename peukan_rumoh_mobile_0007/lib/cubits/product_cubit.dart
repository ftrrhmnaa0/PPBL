import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/product.dart';
import '../models/upload_file.dart';
import '../services/api_service.dart';
import 'product_state.dart';

class ProductCubit extends Cubit<ProductState> {
  final ApiService api;

  ProductCubit(this.api) : super(const ProductState());

  Future<void> loadProducts() async {
    emit(ProductState(
      products: state.products,
      isLoading: true,
    ));

    try {
      final products = await api.getProducts();
      emit(ProductState(products: products));
    } on ApiException catch (e) {
      emit(ProductState(
        products: state.products,
        errorText: e.message,
      ));
    }
  }

  Future<bool> saveProduct({
    int? id,
    required Map<String, String> fields,
    UploadFile? image,
  }) async {
    emit(ProductState(
      products: state.products,
      isSaving: true,
    ));

    try {
      final Product product;

      if (id == null) {
        product = await api.createProduct(fields, image);
      } else {
        product = await api.updateProduct(id, fields, image);
      }

      final products = [...state.products];

      if (id == null) {
        products.insert(0, product);
      } else {
        final index = products.indexWhere((p) => p.id == id);
        if (index != -1) products[index] = product;
      }

      emit(ProductState(
        products: products,
        message: 'Produk berhasil disimpan',
      ));

      return true;
    } on ApiException catch (e) {
      emit(ProductState(
        products: state.products,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }

  Future<bool> deleteProduct(int id) async {
    emit(ProductState(
      products: state.products,
      isSaving: true,
    ));

    try {
      await api.deleteProduct(id);

      final products = state.products
          .where((p) => p.id != id)
          .toList();

      emit(ProductState(
        products: products,
        message: 'Produk berhasil dihapus',
      ));

      return true;
    } on ApiException catch (e) {
      emit(ProductState(
        products: state.products,
        message: e.message,
        isError: true,
      ));

      return false;
    }
  }
}