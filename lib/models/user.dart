class UsersModel {
  int? id;
  String name;
  String email;
  String? password;
  String image;
  String? createdAt;

  UsersModel({
    this.id,
    required this.name,
    required this.email,
    this.password,
    this.image = "",
    this.createdAt,
  });

  factory UsersModel.fromJson(Map<String, dynamic> json) {
    return UsersModel(
      id: _safeInt(json['id']),
      name: _safeString(json['name']),
      email: _safeString(json['email']),
      password: _safeString(json['password']),
      image: _safeImage(json['image']),
      createdAt: _safeString(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "email": email,
    "password": password,
    "image": image,
    "created_at": createdAt,
  };

  // Helper for multipart fields
  Map<String, String> toMultipartFields() {
    final map = {"name": name, "email": email};
    if (password != null) map["password"] = password!;
    return map;
  }

  static int? _safeInt(dynamic value) {
    if (value == null) return null;
    final s = value.toString().trim();
    if (s.isEmpty || s == "null") return null;
    return int.tryParse(s);
  }

  static String _safeString(dynamic value) {
    if (value == null) return "";
    final s = value.toString().trim();
    if (s.isEmpty || s == "null") return "";
    return s;
  }

  static String _safeImage(dynamic value) {
    if (value == null) return "";
    final s = value.toString().trim();
    if (s.isEmpty || s == "null") return "";
    return s;
  }
}
