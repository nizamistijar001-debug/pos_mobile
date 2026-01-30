import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final ProductModel? product;
  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController categoryIdController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController stockController = TextEditingController();

  XFile? selectedXFile;
  File? selectedImage;
  String initialImageUrl = "";

  @override
  void initState() {
    super.initState();

    if (widget.product != null) {
      nameController.text = widget.product!.name;
      categoryIdController.text = widget.product?.categoryId?.toString() ?? '';
      priceController.text = widget.product?.price?.toString() ?? '';
      descController.text = widget.product?.description ?? '';
      stockController.text = widget.product?.stock?.toString() ?? '';
      initialImageUrl = widget.product?.image ?? '';
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final xfile = await picker.pickImage(source: ImageSource.gallery);

    if (xfile != null) {
      setState(() {
        selectedXFile = xfile;

        if (!kIsWeb) {
          selectedImage = File(xfile.path);
        } else {
          selectedImage = null;
        }
      });
    }
  }

  Future<void> submit() async {
    if (!_formKey.currentState!.validate()) return;

    final prod = ProductModel(
      id: widget.product?.id,
      name: nameController.text,
      categoryId: int.tryParse(categoryIdController.text) ?? 0,
      price: double.tryParse(priceController.text) ?? 0.0,
      description: descController.text.isEmpty ? null : descController.text,
      stock: int.tryParse(stockController.text) ?? 0,
      image: initialImageUrl,
    );

    bool success;

    if (widget.product == null) {
      success = await ApiService.uploadProduct(prod, selectedXFile);
    } else {
      success = await ApiService.updateProductWithImage(prod, selectedXFile);
    }

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan product")));
    }
  }

  InputDecoration fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      labelStyle: const TextStyle(fontWeight: FontWeight.w500),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      appBar: AppBar(
        title: Text(widget.product == null ? "Tambah Produk" : "Edit Produk"),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: fieldDecoration("Nama Produk"),
                  validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: categoryIdController,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration("Category ID"),
                  validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration("Harga"),
                  validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: descController,
                  decoration: fieldDecoration("Deskripsi"),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: fieldDecoration("Stock"),
                  validator: (v) => v!.isEmpty ? "Wajib diisi" : null,
                ),
                const SizedBox(height: 20),

                ElevatedButton.icon(
                  onPressed: pickImage,
                  icon: const Icon(Icons.photo_camera),
                  label: const Text("Pilih Gambar"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
                const SizedBox(height: 12),

                if (!kIsWeb && selectedImage != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(selectedImage!, height: 160),
                  ),

                if (kIsWeb && selectedXFile != null)
                  FutureBuilder(
                    future: selectedXFile!.readAsBytes(),
                    builder: (c, snapshot) {
                      if (snapshot.hasData) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(snapshot.data!, height: 160),
                        );
                      }
                      return const SizedBox();
                    },
                  ),

                if (selectedXFile == null && initialImageUrl.trim().isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      ApiService.fixUrl(initialImageUrl),
                      height: 160,
                      errorBuilder: (c, e, s) => const SizedBox(),
                    ),
                  ),

                const SizedBox(height: 28),

                ElevatedButton(
                  onPressed: submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Text(
                    "Simpan",
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
