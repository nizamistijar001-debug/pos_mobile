class TransactionModel {
  int? id;
  int productId;
  int quantity;
  double totalPrice;
  String? buyerName;
  String? saleDate;

  TransactionModel({
    this.id,
    required this.productId,
    required this.quantity,
    required this.totalPrice,
    this.buyerName,
    this.saleDate,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      productId: json['product_id'] != null
          ? int.tryParse(json['product_id'].toString()) ?? 0
          : 0,
      quantity: json['quantity'] != null
          ? int.tryParse(json['quantity'].toString()) ?? 0
          : 0,
      totalPrice: json['total_price'] != null
          ? double.tryParse(json['total_price'].toString()) ?? 0.0
          : 0.0,
      buyerName: json['buyer_name']?.toString(),
      saleDate: json['sale_date']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    "id": id,
    "product_id": productId,
    "quantity": quantity,
    "total_price": totalPrice,
    "buyer_name": buyerName ?? '',
    "sale_date": saleDate ?? '',
  };
}
