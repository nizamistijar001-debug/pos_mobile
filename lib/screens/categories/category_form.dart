import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../services/api_service.dart';

class CategoryFormScreen extends StatefulWidget {
  final CategoryModel? category;
  const CategoryFormScreen({super.key, this.category});

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      nameController.text = widget.category!.name;
      descController.text = widget.category!.description ?? '';
    }
  }

  void submit() async {
    if (!_formKey.currentState!.validate()) return;

    final cat = CategoryModel(
      id: widget.category?.id,
      name: nameController.text,
      description: descController.text.isEmpty ? null : descController.text,
    );

    bool success;
    if (widget.category == null) {
      success = await ApiService.createCategory(cat);
    } else {
      success = await ApiService.updateCategory(cat);
    }

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Gagal menyimpan category")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.category == null ? "Tambah Category" : "Edit Category",
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
                validator: (value) => value!.isEmpty ? "Wajib diisi" : null,
              ),
              TextFormField(
                controller: descController,
                decoration: const InputDecoration(labelText: "Description"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: submit, child: const Text("Simpan")),
            ],
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../../models/category.dart';
// import '../../services/api_service.dart';

// class CategoryFormScreen extends StatefulWidget {
//   final CategoryModel? category;
//   const CategoryFormScreen({super.key, this.category});

//   @override
//   State<CategoryFormScreen> createState() => _CategoryFormScreenState();
// }

// class _CategoryFormScreenState extends State<CategoryFormScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController nameController = TextEditingController();
//   final TextEditingController descController = TextEditingController();

//   @override
//   void initState() {
//     super.initState();
//     if (widget.category != null) {
//       nameController.text = widget.category!.name;
//       descController.text = widget.category!.description ?? '';
//     }
//   }

//   void submit() async {
//     if (!_formKey.currentState!.validate()) return;

//     final cat = CategoryModel(
//       id: widget.category?.id,
//       name: nameController.text,
//       description: descController.text.isEmpty ? null : descController.text,
//     );

//     bool success;
//     if (widget.category == null) {
//       success = await ApiService.createCategory(cat);
//     } else {
//       success = await ApiService.updateCategory(cat);
//     }

//     if (success) {
//       Navigator.pop(context, true);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text("Gagal menyimpan category")));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//           title: Text(widget.category == null ? "Tambah Category" : "Edit Category")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Form(
//             key: _formKey,
//             child: ListView(
//               children: [
//                 TextFormField(
//                   controller: nameController,
//                   decoration: const InputDecoration(labelText: "Name"),
//                   validator: (value) => value!.isEmpty ? "Wajib diisi" : null,
//                 ),
//                 TextFormField(
//                   controller: descController,
//                   decoration: const InputDecoration(labelText: "Description"),
//                 ),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   onPressed: submit,
//                   child: const Text("Simpan"),
//                 ),
//               ],
//             )),
//       ),
//     );
//   }
// }
