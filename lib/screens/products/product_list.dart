import 'package:flutter/material.dart';
import 'package:pos_mobile/models/category.dart';
import '../../models/product.dart';
import '../../services/api_service.dart';
import 'product_form.dart';
import 'package:animate_do/animate_do.dart';
import 'package:shimmer/shimmer.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<ProductModel> products = [];
  List<CategoryModel> categories = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    setState(() => loading = true);
    try {
      final fetchedCategories = await ApiService.getCategories();
      final fetchedProducts = await ApiService.getProducts();
      setState(() {
        categories = fetchedCategories;
        products = fetchedProducts;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memuat data: $e")));
    }
  }

  Future<void> deleteProduct(int id) async {
    final success = await ApiService.deleteProduct(id);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Produk berhasil dihapus")));
      fetchData();
    }
  }

  Future<void> editProduct(ProductModel prod) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: prod)),
    );
    if (result == true) fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F5F7),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: const Text(
          "Products",
          style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.black87),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ProductFormScreen()),
              );
              if (result == true) fetchData();
            },
          ),
        ],
      ),
      body: loading
          ? Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: GridView.builder(
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 3 / 4,
                  ),
                  itemBuilder: (context, index) => Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
              ),
            )
          : products.isEmpty
          ? const Center(
              child: Text(
                "Belum ada produk",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  int crossAxisCount = constraints.maxWidth ~/ 280;
                  if (crossAxisCount < 1) crossAxisCount = 1;

                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 3 / 4,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final prod = products[index];
                      return FadeInUp(
                        duration: Duration(milliseconds: 200 + index * 50),
                        child: ProductCardSwipe(
                          prod: prod,
                          categories: categories,
                          onEdit: editProduct,
                          onDelete: deleteProduct,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
    );
  }
}

class ProductCardSwipe extends StatefulWidget {
  final ProductModel prod;
  final List<CategoryModel> categories;
  final Future<void> Function(ProductModel) onEdit;
  final Future<void> Function(int) onDelete;

  const ProductCardSwipe({
    super.key,
    required this.prod,
    required this.categories,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  State<ProductCardSwipe> createState() => _ProductCardSwipeState();
}

class _ProductCardSwipeState extends State<ProductCardSwipe> {
  bool isHover = false;
  double xRotation = 0;
  double yRotation = 0;

  void _onHover(PointerEvent event, BoxConstraints constraints) {
    final local = event.localPosition;
    final centerX = constraints.maxWidth / 2;
    final centerY = constraints.maxHeight / 2;
    setState(() {
      yRotation = (local.dx - centerX) / centerX * 0.05;
      xRotation = -(local.dy - centerY) / centerY * 0.05;
    });
  }

  void _resetRotation() {
    setState(() {
      xRotation = 0;
      yRotation = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final prod = widget.prod;

    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          onEnter: (_) => setState(() => isHover = true),
          onExit: (_) {
            setState(() => isHover = false);
            _resetRotation();
          },
          onHover: (event) => _onHover(event, constraints),
          child: Dismissible(
            key: ValueKey(prod.id),
            background: Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.blue,
              child: const Icon(Icons.edit, color: Colors.white),
            ),
            secondaryBackground: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                await widget.onEdit(prod);
                return false; // cancel dismissal
              } else if (direction == DismissDirection.endToStart) {
                final confirm = await showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text("Hapus Produk"),
                    content: const Text(
                      "Apakah Anda yakin ingin menghapus produk ini?",
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Batal"),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Hapus"),
                      ),
                    ],
                  ),
                );
                if (confirm == true) {
                  await widget.onDelete(prod.id!);
                  return true;
                }
              }
              return false;
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.001)
                ..rotateX(xRotation)
                ..rotateY(yRotation)
                ..scale(isHover ? 1.07 : 1.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xffFFE4FF), Color(0xffD9E9FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: isHover ? 20 : 8,
                    offset: Offset(0, isHover ? 12 : 4),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: prod.image.isNotEmpty
                          ? Image.network(
                              "http://localhost/pos_api/uploads_users/${prod.image}",
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.image_not_supported,
                                size: 50,
                              ),
                            )
                          : const Icon(Icons.image_not_supported, size: 50),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    prod.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Kategori: ${prod.getCategoryName(widget.categories)}",
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    "Harga: Rp ${prod.price?.toStringAsFixed(0) ?? '-'}",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.green,
                      fontSize: 13,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        "Stok: ${prod.stock ?? '-'}",
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.circle,
                        size: 10,
                        color: (prod.stock ?? 0) > 10
                            ? Colors.green
                            : (prod.stock ?? 0) > 0
                            ? Colors.orange
                            : Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
