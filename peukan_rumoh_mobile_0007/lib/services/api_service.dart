
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/user.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/upload_file.dart';

class ApiException implements Exception {
  final String message;
  final int statusCode;

  ApiException(this.message, this.statusCode);

  @override
  String toString() => message;
}

class ApiService {
  Uri url(String path) {
    return Uri.parse('${ApiConfig.baseUrl}$path');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
  }

  Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  Future<Map<String, String>> headers({bool auth = false}) async {
    final result = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };

    if (auth) {
      final token = await getToken();

      if (token != null) {
        result['Authorization'] = 'Bearer $token';
      }
    }

    return result;
  }

  Future<dynamic> send(
    Future<http.Response> Function() request,
  ) async {
    http.Response response;

    try {
      response = await request().timeout(
        const Duration(seconds: 10),
      );
    } catch (_) {
      throw ApiException(
        'Tidak bisa terhubung ke server',
        0,
      );
    }

    dynamic data;

    try {
      data = jsonDecode(response.body);
    } catch (_) {
      data = null;
    }

    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return data;
    }

    String message =
        'Terjadi kesalahan (${response.statusCode})';

    if (data is Map && data['errors'] is Map) {
      final errors = data['errors'] as Map;

      message = errors.values
          .map((e) => (e as List).first)
          .join('\n');
    } else if (data is Map && data['message'] != null) {
      message = data['message'].toString();
    }

    if (response.statusCode == 401) {
      message = 'Sesi login habis, silakan login kembali';
    } else if (response.statusCode == 403) {
      message = 'Anda tidak memiliki akses';
    } else if (response.statusCode == 404) {
      message = 'Data tidak ditemukan';
    } else if (response.statusCode == 409) {
      message = data is Map
          ? (data['message'] ?? 'Data sudah tersedia').toString()
          : 'Data sudah tersedia';
    } else if (response.statusCode == 422) {
      message = data is Map
          ? (data['message'] ?? message).toString()
          : message;
    }

    throw ApiException(message, response.statusCode);
  }

  // AUTH

  Future<void> register(
    String name,
    String email,
    String password,
  ) async {
    await send(() async => http.post(
      url('/auth/register'),
      headers: await headers(),
      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
      }),
    ));
  }

  Future<User> login(String email, String password) async {
    final data = await send(() async => http.post(
      url('/auth/login'),
      headers: await headers(),
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    ));

    await saveToken(data['access_token']);

    return User.fromJson(data['user']);
  }

  Future<User> getMe() async {
    final data = await send(() async => http.get(
      url('/auth/me'),
      headers: await headers(auth: true),
    ));

    return User.fromJson(data);
  }

  Future<void> logout() async {
    try {
      await send(() async => http.post(
        url('/auth/logout'),
        headers: await headers(auth: true),
      ));
    } finally {
      await removeToken();
    }
  }

  // PRODUCTS

  Future<List<Product>> getProducts() async {
    final data = await send(() async => http.get(
      url('/products'),
      headers: await headers(),
    ));

    return (data as List)
        .map((item) => Product.fromJson(item))
        .toList();
  }

  Future<Product> getProduct(int id) async {
    final data = await send(() async => http.get(
      url('/products/$id'),
      headers: await headers(),
    ));

    return Product.fromJson(data);
  }

  Future<Product> createProduct(
    Map<String, String> fields,
    UploadFile? image,
  ) async {
    final request = http.MultipartRequest(
      'POST',
      url('/products'),
    );

    final h = await headers(auth: true);
    h.remove('Content-Type');

    request.headers.addAll(h);
    request.fields.addAll(fields);

    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        image.bytes,
        filename: image.name,
      ));
    }

    final streamed = await http.Client().send(request);
    final response = await http.Response.fromStream(streamed);

    final data = await send(() async => response);

    return Product.fromJson(data);
  }

  Future<Product> updateProduct(
    int id,
    Map<String, String> fields,
    UploadFile? image,
  ) async {
    final request = http.MultipartRequest(
      'POST',
      url('/products/$id'),
    );

    final h = await headers(auth: true);
    h.remove('Content-Type');

    request.headers.addAll(h);
    request.fields.addAll(fields);
    request.fields['_method'] = 'PATCH';

    if (image != null) {
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        image.bytes,
        filename: image.name,
      ));
    }

    final streamed = await http.Client().send(request);
    final response = await http.Response.fromStream(streamed);

    final data = await send(() async => response);

    return Product.fromJson(data);
  }

  Future<void> deleteProduct(int id) async {
    await send(() async => http.delete(
      url('/products/$id'),
      headers: await headers(auth: true),
    ));
  }

  // ORDERS

  Future<List<Order>> getOrders() async {
    final data = await send(() async => http.get(
      url('/orders'),
      headers: await headers(auth: true),
    ));

    return (data as List)
        .map((item) => Order.fromJson(item))
        .toList();
  }

  // MEMBUAT PESANAN
 
Future<Order> createOrder(
  int productId,
  int quantity,
) async {
  final data = await send(() async => http.post(
    url('/orders'),
    headers: await headers(auth: true),
    body: jsonEncode({
      'product_id': productId,
      'jumlah': quantity,
      'status': 'Menunggu',
    }),
  ));

  return Order.fromJson(data);
}


  // MENGUBAH STATUS PESANAN
  Future<Order> updateOrder(
    int id,
    String status,
  ) async {
    final data = await send(() async => http.patch(
      url('/orders/$id'),
      headers: await headers(auth: true),
      body: jsonEncode({
        'status': status,
      }),
    ));

    return Order.fromJson(data);
  }

  // MENGHAPUS PESANAN
  Future<void> deleteOrder(int id) async {
    await send(() async => http.delete(
      url('/orders/$id'),
      headers: await headers(auth: true),
    ));
  }
}
