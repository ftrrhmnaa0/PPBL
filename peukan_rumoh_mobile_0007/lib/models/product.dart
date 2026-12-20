
class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String? imageUrl;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.tryParse(json['id'].toString()) ?? 0,

      name: json['nama'] ?? json['name'] ?? '',

      description:
          json['deskripsi'] ?? json['description'] ?? '',

      price: double.tryParse(
            (json['harga'] ?? json['price'] ?? '0').toString(),
          ) ??
          0.0,

      stock: int.tryParse(
            (json['stok'] ?? json['stock'] ?? '0').toString(),
          ) ??
          0,

      imageUrl: json['gambar'] ?? json['image_url'],
    );
  }
}
