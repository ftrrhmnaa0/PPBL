
import 'product.dart';

class Order {
  final int id;
  final int userId;
  final int productId;
  final int jumlah;
  final double totalHarga;
  final String status;
  final Product? product;

  Order({
    required this.id,
    required this.userId,
    required this.productId,
    required this.jumlah,
    required this.totalHarga,
    required this.status,
    this.product,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: int.tryParse(json['id'].toString()) ?? 0,
      userId: int.tryParse(json['user_id'].toString()) ?? 0,
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      jumlah: int.tryParse(json['jumlah'].toString()) ?? 0,
      totalHarga: double.tryParse(
            json['total_harga'].toString(),
          ) ??
          0.0,
      status: json['status']?.toString() ?? 'Menunggu',
      product: json['product'] != null
          ? Product.fromJson(json['product'])
          : null,
    );
  }
}
