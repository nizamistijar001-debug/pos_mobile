import 'category.dart';

class ProductModel {
  int? id;
  String name;
  String? description;
  String? createdAt;
  int? categoryId;
  double? price;
  int? stock;
  String image;

  ProductModel({
    this.id,
    required this.name,
    this.description,
    this.createdAt,
    this.categoryId,
    this.price,
    this.stock,
    this.image = "",
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: _safeInt(json['id']),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
      createdAt: json['created_at']?.toString(),
      categoryId: _safeInt(json['category_id']),
      price: _safeDouble(json['price']),
      stock: _safeInt(json['stock']),
      image: _safeImage(json['image']),
    );
  }

  // Getter untuk mapping categoryId ke categoryName
  String getCategoryName(List<CategoryModel> categories) {
    final cat = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => CategoryModel(id: 0, name: 'Tidak diketahui'),
    );
    return cat.name;
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "description": description,
        "created_at": createdAt,
        "category_id": categoryId,
        "price": price,
        "stock": stock,
        "image": image,
      };

  static int? _safeInt(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    if (s.isEmpty || s == "null") return null;
    return int.tryParse(s);
  }

  static double? _safeDouble(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    if (s.isEmpty || s == "null") return null;
    return double.tryParse(s);
  }

  static String _safeImage(dynamic value) {
    if (value == null) return "";
    final s = value.toString().trim();
    if (s.isEmpty || s == "null") return "";
    return s;
  }
}


// class ProductModel {
//   int? id;
//   String name;
//   String? description;
//   String? createdAt;
//   int? categoryId;
//   double? price;
//   int? stock;
//   String image;

//   ProductModel({
//     this.id,
//     required this.name,
//     this.description,
//     this.createdAt,
//     this.categoryId,
//     this.price,
//     this.stock,
//     this.image = "",
//   });

//   factory ProductModel.fromJson(Map<String, dynamic> json) {
//     return ProductModel(
//       id: _safeInt(json['id']),
//       name: json['name']?.toString() ?? '',
//       description: json['description']?.toString(),
//       createdAt: json['created_at']?.toString(),
//       categoryId: _safeInt(json['category_id']),
//       price: _safeDouble(json['price']),
//       stock: _safeInt(json['stock']),
//       image: _safeImage(json['image']),
//     );
//   }

//   get categoryName => null;

//   get categoryname => null;

//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "name": name,
//     "description": description,
//     "created_at": createdAt,
//     "category_id": categoryId,
//     "price": price,
//     "stock": stock,
//     "image": image,
//   };

//   static int? _safeInt(dynamic value) {
//     if (value == null) return null;
//     final s = value.toString().trim();
//     if (s.isEmpty || s == "null") return null;
//     return int.tryParse(s);
//   }

//   static double? _safeDouble(dynamic value) {
//     if (value == null) return null;
//     final s = value.toString().trim();
//     if (s.isEmpty || s == "null") return null;
//     return double.tryParse(s);
//   }

//   static String _safeImage(dynamic value) {
//     if (value == null) return "";
//     final s = value.toString().trim();
//     if (s.isEmpty || s == "null") return "";
//     return s;
//   }
// }