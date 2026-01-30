import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../models/user.dart';
import '../models/category.dart';
import '../models/product.dart';
import '../models/transaction.dart';
import '../models/dashboard_model.dart';
import '../utils/constants.dart';

class ApiService {
  static const String baseUrl = Constants.baseUrl;
  static const Duration timeoutDuration = Duration(seconds: 10);

  /// Ambil total penjualan per hari (0 = Mon, ..., 6 = Sun)
  static Future<List<double>> getWeeklySales() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/weekly_sales.php'))
          .timeout(timeoutDuration);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          // Misal API mengembalikan list angka: [120, 150, 100, ...]
          return (jsonData['data'] as List)
              .map((e) => double.tryParse(e.toString()) ?? 0)
              .toList();
        }
      }
    } catch (e) {
      print("GET WEEKLY SALES ERROR: $e");
    }
    return List.generate(7, (_) => 0.0); // default 0 jika gagal
  }

  // static Future<List<WeeklySales>> getWeeklySales() async {
  //   try {
  //     final response = await http
  //         .get(Uri.parse('$baseUrl/weekly_sales.php'))
  //         .timeout(timeoutDuration);

  //     if (response.statusCode == 200 && response.body.isNotEmpty) {
  //       final jsonData = json.decode(response.body);
  //       if (jsonData['status'] == 'success' && jsonData['data'] is List) {
  //         return (jsonData['data'] as List)
  //             .map((e) => WeeklySales.fromJson(e))
  //             .toList();
  //       }
  //     }
  //   } catch (e) {
  //     print("GET WEEKLY SALES ERROR: $e");
  //   }
  //   return [];
  // }

  /// ===========================
  /// DASHBOARD
  /// ===========================
  static Future<DashboardModel?> getDashboard() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/dashboard.php'))
          .timeout(timeoutDuration);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] != null) {
          return DashboardModel.fromJson(jsonData['data']);
        }
      }
    } catch (e) {
      print("GET DASHBOARD ERROR: $e");
    }
    return null;
  }

  /// Fix URL gambar jika relatif
  static String fixUrl(String img) {
    if (img.startsWith("http")) return img;
    String url = "$baseUrl/$img";
    url = url.replaceAll("//", "/");
    url = url.replaceFirst("http:/", "http://");
    url = url.replaceFirst("https:/", "https://");
    return url;
  }

  /// Generic GET list
  static Future<List<T>> _getList<T>(
    String endpoint,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/$endpoint'))
          .timeout(timeoutDuration);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          return (jsonData['data'] as List).map((e) => fromJson(e)).toList();
        }
      }
    } catch (e) {
      print("GET $endpoint error: $e");
    }
    return [];
  }

  /// Generic POST / UPDATE
  static Future<bool> _postOrUpdate(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    try {
      final cleanBody = body.map(
        (key, value) => MapEntry(key, value?.toString() ?? ''),
      );
      final response = await http
          .post(Uri.parse('$baseUrl/$endpoint'), body: cleanBody)
          .timeout(timeoutDuration);
      if (response.body.isEmpty) return false;
      final jsonData = json.decode(response.body);
      return jsonData['status'] == 'success';
    } catch (e) {
      print("POST/UPDATE $endpoint error: $e");
      return false;
    }
  }

  /// Generic DELETE
  static Future<bool> _delete(String endpoint, int id) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/$endpoint?id=$id'))
          .timeout(timeoutDuration);
      if (response.body.isEmpty) return false;
      final jsonData = json.decode(response.body);
      return jsonData['status'] == 'success';
    } catch (e) {
      print("DELETE $endpoint error: $e");
      return false;
    }
  }

  /// ===========================
  /// USERS
  /// ===========================
  static Future<List<UsersModel>> getUsers() async =>
      _getList('users.php', (json) => UsersModel.fromJson(json));

  static Future<bool> createUser(UsersModel user) async =>
      _postOrUpdate('users.php', {
        "name": user.name,
        "email": user.email,
        "password": user.password ?? "",
        "image": user.image,
      });

  static Future<bool> updateUser(UsersModel user) async =>
      _postOrUpdate('users.php?id=${user.id}', {
        "name": user.name,
        "email": user.email,
        "password": user.password ?? "",
        "image": user.image,
      });

  static Future<bool> deleteUser(int id) async => _delete('users.php', id);

  /// Upload user dengan image
  static Future<bool> uploadUser(UsersModel user, XFile? file) async {
    try {
      var uri = Uri.parse("$baseUrl/users.php");
      var request = http.MultipartRequest("POST", uri);
      request.fields.addAll(user.toMultipartFields());

      if (file != null) {
        if (kIsWeb) {
          final bytes = await file.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes("image", bytes, filename: file.name),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath("image", file.path),
          );
        }
      }

      var response = await request.send();
      var body = await response.stream.bytesToString();
      if (kDebugMode) print("UPLOAD USER RESPONSE: $body");
      final jsonData = json.decode(body);
      return jsonData["status"] == "success";
    } catch (e) {
      print("UPLOAD USER ERROR: $e");
      return false;
    }
  }

  static Future<bool> updateUserWithImage(UsersModel user, XFile? file) async {
    try {
      var uri = Uri.parse("$baseUrl/users.php?id=${user.id}");
      var request = http.MultipartRequest("POST", uri);
      request.fields.addAll(user.toMultipartFields());

      if (file != null) {
        if (kIsWeb) {
          final bytes = await file.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes("image", bytes, filename: file.name),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath("image", file.path),
          );
        }
      }

      var response = await request.send();
      var body = await response.stream.bytesToString();
      if (kDebugMode) print("UPDATE USER RESPONSE: $body");
      final jsonData = json.decode(body);
      return jsonData["status"] == "success";
    } catch (e) {
      print("UPDATE USER ERROR: $e");
      return false;
    }
  }

  /// ===========================
  /// CATEGORIES
  /// ===========================
  static Future<List<CategoryModel>> getCategories() async =>
      _getList('categories.php', (json) => CategoryModel.fromJson(json));

  static Future<bool> createCategory(CategoryModel cat) async =>
      _postOrUpdate('categories.php', cat.toJson());

  static Future<bool> updateCategory(CategoryModel cat) async =>
      _postOrUpdate('categories.php?id=${cat.id}', cat.toJson());

  static Future<bool> deleteCategory(int id) async =>
      _delete('categories.php', id);

  /// ===========================
  /// PRODUCTS
  /// ===========================
  static Future<List<ProductModel>> getProducts() async =>
      _getList('products.php', (json) => ProductModel.fromJson(json));

  static Future<bool> createProduct(ProductModel prod) async =>
      _postOrUpdate('products.php', prod.toJson());

  static Future<bool> updateProduct(ProductModel prod) async =>
      _postOrUpdate('products.php?id=${prod.id}', prod.toJson());

  static Future<bool> deleteProduct(int id) async =>
      _delete('products.php', id);

  static Future<bool> uploadProduct(ProductModel prod, XFile? file) async {
    try {
      var uri = Uri.parse("$baseUrl/products.php");
      var request = http.MultipartRequest("POST", uri);

      request.fields["name"] = prod.name;
      request.fields["category_id"] = prod.categoryId?.toString() ?? "";
      request.fields["price"] = prod.price?.toString() ?? "";
      request.fields["stock"] = prod.stock?.toString() ?? "";
      request.fields["description"] = prod.description ?? "";

      if (file != null) {
        if (kIsWeb) {
          final bytes = await file.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes("image", bytes, filename: file.name),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath("image", file.path),
          );
        }
      }

      var response = await request.send();
      var body = await response.stream.bytesToString();
      final jsonData = json.decode(body);
      return jsonData["status"] == "success";
    } catch (e) {
      print("UPLOAD PRODUCT ERROR: $e");
      return false;
    }
  }

  static Future<bool> updateProductWithImage(
    ProductModel prod,
    XFile? file,
  ) async {
    try {
      var uri = Uri.parse("$baseUrl/products.php?id=${prod.id}");
      var request = http.MultipartRequest("POST", uri);

      request.fields["name"] = prod.name;
      request.fields["category_id"] = prod.categoryId?.toString() ?? "";
      request.fields["price"] = prod.price?.toString() ?? "";
      request.fields["stock"] = prod.stock?.toString() ?? "";
      request.fields["description"] = prod.description ?? "";

      if (file != null) {
        if (kIsWeb) {
          final bytes = await file.readAsBytes();
          request.files.add(
            http.MultipartFile.fromBytes("image", bytes, filename: file.name),
          );
        } else {
          request.files.add(
            await http.MultipartFile.fromPath("image", file.path),
          );
        }
      }

      var response = await request.send();
      var body = await response.stream.bytesToString();
      final jsonData = json.decode(body);
      return jsonData["status"] == "success";
    } catch (e) {
      print("UPDATE PRODUCT ERROR: $e");
      return false;
    }
  }

  /// ===========================
  /// TRANSACTIONS
  /// ===========================
  static Future<List<TransactionModel>> getTransactions() async =>
      _getList('transactions.php', (json) => TransactionModel.fromJson(json));

  static Future<bool> createTransaction(TransactionModel tx) async =>
      _postOrUpdate('transactions.php', tx.toJson());

  static Future<bool> updateTransaction(TransactionModel tx) async =>
      _postOrUpdate('transactions.php?id=${tx.id}', tx.toJson());

  static Future<bool> deleteTransaction(int id) async =>
      _delete('transactions.php', id);

  /// Ambil transaksi terbaru (misal 5 transaksi terakhir)
  static Future<List<TransactionModel>> getLatestTransactions({
    int limit = 5,
  }) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/transactions.php?latest=$limit'))
          .timeout(timeoutDuration);

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        final jsonData = json.decode(response.body);
        if (jsonData['status'] == 'success' && jsonData['data'] is List) {
          return (jsonData['data'] as List)
              .map((e) => TransactionModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      print("GET latest transactions error: $e");
    }
    return [];
  }
}
