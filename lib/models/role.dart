class RoleModel {
  int? id;
  String role_name;

  RoleModel({this.id, required this.role_name});

  factory RoleModel.fromJson(Map<String, dynamic> json) {
    return RoleModel(
      id: int.tryParse(json['id'].toString()),
      role_name: json['name']?.toString() ?? "",
    );
  }
}
