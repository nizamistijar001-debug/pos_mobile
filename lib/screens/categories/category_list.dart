import 'package:flutter/material.dart';
import '../../models/category.dart';
import '../../services/api_service.dart';
import 'category_form.dart';

class CategoryListScreen extends StatefulWidget {
  const CategoryListScreen({super.key});

  @override
  State<CategoryListScreen> createState() => _CategoryListScreenState();
}

class _CategoryListScreenState extends State<CategoryListScreen> {
  List<CategoryModel> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  void fetchCategories() async {
    setState(() => loading = true);
    try {
      var data = await ApiService.getCategories() ?? [];
      setState(() {
        categories = data;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memuat kategori: $e")));
    }
  }

  void deleteCategory(int? id) async {
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("ID kategori tidak tersedia")),
      );
      return;
    }

    try {
      bool success = await ApiService.deleteCategory(id) ?? false;
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Category berhasil dihapus")),
        );
        fetchCategories();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gagal menghapus kategori")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal menghapus kategori: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Categories"),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              bool? result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
              );
              if (result == true) fetchCategories();
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : categories.isEmpty
          ? const Center(child: Text("Belum ada kategori"))
          : ListView.builder(
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return ListTile(
                  title: Text(cat.name ?? 'Tidak ada nama'),
                  subtitle: Text(cat.description ?? ''),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          bool? result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CategoryFormScreen(category: cat),
                            ),
                          );
                          if (result == true) fetchCategories();
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => deleteCategory(cat.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../../models/category.dart';
// import '../../services/api_service.dart';
// import 'category_form.dart';

// class CategoryListScreen extends StatefulWidget {
//   const CategoryListScreen({super.key});

//   @override
//   State<CategoryListScreen> createState() => _CategoryListScreenState();
// }

// class _CategoryListScreenState extends State<CategoryListScreen> {
//   List<CategoryModel> categories = [];
//   bool loading = true;

//   @override
//   void initState() {
//     super.initState();
//     fetchCategories();
//   }

//   void fetchCategories() async {
//     setState(() => loading = true);
//     try {
//       var data = await ApiService.getCategories() ?? [];
//       setState(() {
//         categories = data;
//         loading = false;
//       });
//     } catch (e) {
//       setState(() => loading = false);
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Gagal memuat kategori: $e")));
//     }
//   }

//   void deleteCategory(int? id) async {
//     if (id == null) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(const SnackBar(content: Text("ID kategori tidak tersedia")));
//       return;
//     }

//     try {
//       bool success = await ApiService.deleteCategory(id) ?? false;
//       if (success) {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(const SnackBar(content: Text("Category berhasil dihapus")));
//         fetchCategories();
//       } else {
//         ScaffoldMessenger.of(context)
//             .showSnackBar(const SnackBar(content: Text("Gagal menghapus kategori")));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text("Gagal menghapus kategori: $e")));
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Categories"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add),
//             onPressed: () async {
//               bool? result = await Navigator.push(
//                 context,
//                 MaterialPageRoute(builder: (_) => const CategoryFormScreen()),
//               );
//               if (result == true) fetchCategories();
//             },
//           ),
//         ],
//       ),
//       body: loading
//           ? const Center(child: CircularProgressIndicator())
//           : categories.isEmpty
//               ? const Center(child: Text("Belum ada kategori"))
//               : ListView.builder(
//                   itemCount: categories.length,
//                   itemBuilder: (context, index) {
//                     final cat = categories[index];
//                     return ListTile(
//                       title: Text(cat.name ?? 'Tidak ada nama'),
//                       subtitle: Text(cat.description ?? ''),
//                       trailing: Row(
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           IconButton(
//                             icon: const Icon(Icons.edit),
//                             onPressed: () async {
//                               bool? result = await Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                     builder: (_) => CategoryFormScreen(category: cat)),
//                               );
//                               if (result == true) fetchCategories();
//                             },
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.delete),
//                             onPressed: () => deleteCategory(cat.id),
//                           ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//     );
//   }
// }
