import 'package:flutter/material.dart';
import '../../models/transaction.dart';
import '../../services/api_service.dart';

class TransactionFormScreen extends StatefulWidget {
  final TransactionModel? transaction;
  const TransactionFormScreen({super.key, this.transaction});

  @override
  State<TransactionFormScreen> createState() => _TransactionFormScreenState();
}

class _TransactionFormScreenState extends State<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController productIdController = TextEditingController();
  final TextEditingController quantityController = TextEditingController();
  final TextEditingController totalPriceController = TextEditingController();
  final TextEditingController buyerNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      productIdController.text = widget.transaction!.productId.toString();
      quantityController.text = widget.transaction!.quantity.toString();
      totalPriceController.text = widget.transaction!.totalPrice.toString();
      buyerNameController.text = widget.transaction!.buyerName ?? '';
    }
  }

  void submit() async {
    if (!_formKey.currentState!.validate()) return;

    final int? productId = int.tryParse(productIdController.text);
    final int? quantity = int.tryParse(quantityController.text);
    final double? totalPrice = double.tryParse(totalPriceController.text);

    if (productId == null || quantity == null || totalPrice == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pastikan input angka valid")),
      );
      return;
    }

    final tx = TransactionModel(
      id: widget.transaction?.id,
      productId: productId,
      quantity: quantity,
      totalPrice: totalPrice,
      buyerName: buyerNameController.text.isEmpty
          ? null
          : buyerNameController.text,
    );

    bool success;
    if (widget.transaction == null) {
      success = await ApiService.createTransaction(tx);
    } else {
      success = await ApiService.updateTransaction(tx);
    }

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menyimpan transaksi")),
      );
    }
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.blue.shade400, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F6F9),
      appBar: AppBar(
        elevation: 1,
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: Text(
          widget.transaction == null ? "Tambah Transaksi" : "Edit Transaksi",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Text(
                    "Form Input Transaksi",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 25),

                  // Product ID
                  TextFormField(
                    controller: productIdController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration("Product ID"),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? "Wajib diisi" : null,
                  ),
                  const SizedBox(height: 16),

                  // Quantity
                  TextFormField(
                    controller: quantityController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration("Quantity"),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? "Wajib diisi" : null,
                  ),
                  const SizedBox(height: 16),

                  // Total Price
                  TextFormField(
                    controller: totalPriceController,
                    keyboardType: TextInputType.number,
                    decoration: _inputDecoration("Total Price"),
                    validator: (value) =>
                        (value == null || value.isEmpty) ? "Wajib diisi" : null,
                  ),
                  const SizedBox(height: 16),

                  // Buyer Name
                  TextFormField(
                    controller: buyerNameController,
                    decoration: _inputDecoration("Buyer Name"),
                  ),

                  const SizedBox(height: 28),

                  // Custom Button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        "Simpan",
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
