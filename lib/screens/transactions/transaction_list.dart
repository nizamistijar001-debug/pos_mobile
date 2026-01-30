// lib/screens/transactions/transaction_list.dart
import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/transaction.dart';
import 'transaction_form.dart';
import 'package:intl/intl.dart';

class TransactionListScreen extends StatefulWidget {
  const TransactionListScreen({super.key});

  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen>
    with SingleTickerProviderStateMixin {
  bool loading = true;
  List<TransactionModel> transactions = [];
  String searchQuery = "";
  DateTimeRange? filterRange;

  // Animation controller
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnim;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fadeAnim = CurvedAnimation(parent: _fadeController, curve: Curves.easeIn);

    fetchTransactions();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> fetchTransactions() async {
    setState(() => loading = true);
    try {
      transactions = await ApiService.getTransactions();
      _fadeController.reset();
      _fadeController.forward();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Gagal memuat transaksi: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  void deleteTransaction(int? id) async {
    if (id == null) return;
    bool success = await ApiService.deleteTransaction(id);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Transaksi berhasil dihapus")),
      );
      fetchTransactions();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menghapus transaksi")),
      );
    }
  }

  String _safeString(String? s) => (s ?? '').toString();

  DateTime? _parseDate(String? s) {
    if (s == null) return null;
    try {
      return DateTime.parse(s);
    } catch (_) {
      try {
        return DateFormat.yMd().parseLoose(s);
      } catch (_) {
        return null;
      }
    }
  }

  List<TransactionModel> _applyFilters() {
    final lowerQuery = searchQuery.trim().toLowerCase();
    final list = transactions.where((tx) {
      final buyer = _safeString(tx.buyerName).toLowerCase();
      final matchesSearch = lowerQuery.isEmpty || buyer.contains(lowerQuery);

      if (filterRange != null) {
        final dt = _parseDate(tx.saleDate);
        if (dt == null) return false;
        final startDate = filterRange!.start;
        final endDate = filterRange!.end
            .add(const Duration(days: 1))
            .subtract(const Duration(seconds: 1));
        return matchesSearch &&
            (dt.isAfter(startDate.subtract(const Duration(seconds: 1))) &&
                dt.isBefore(endDate.add(const Duration(seconds: 1))));
      }
      return matchesSearch;
    }).toList();

    return list;
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final initial =
        filterRange ??
        DateTimeRange(start: now.subtract(const Duration(days: 30)), end: now);
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
      initialDateRange: initial,
    );
    if (picked != null) {
      setState(() => filterRange = picked);
    }
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey.shade600),
          const SizedBox(width: 6),
          Text(
            "$label: ",
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(color: Colors.grey.shade800),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveGrid(List<TransactionModel> list) {
    final width = MediaQuery.of(context).size.width;
    int columns = 1;
    if (width > 1100) {
      columns = 3;
    } else if (width > 700) {
      columns = 2;
    }

    return AnimatedBuilder(
      animation: _fadeAnim,
      builder: (context, child) =>
          FadeTransition(opacity: _fadeAnim, child: child),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
        ),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final tx = list[index];
          final dateStr = _parseDate(tx.saleDate) != null
              ? DateFormat('dd MMM yyyy').format(_parseDate(tx.saleDate)!)
              : (tx.saleDate ?? "-");

          return Dismissible(
            key: ValueKey(tx.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => deleteTransaction(tx.id),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () async {
                    bool? result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TransactionFormScreen(transaction: tx),
                      ),
                    );
                    if (result == true) fetchTransactions();
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: const Color.fromARGB(255, 4, 133, 231),
                              child: Text(
                                tx.buyerName?.substring(0, 1).toUpperCase() ??
                                    "?",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                tx.buyerName ?? "-",
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            PopupMenuButton(
                              icon: const Icon(Icons.more_vert, size: 20),
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  bool? result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TransactionFormScreen(
                                        transaction: tx,
                                      ),
                                    ),
                                  );
                                  if (result == true) fetchTransactions();
                                } else if (value == 'delete') {
                                  deleteTransaction(tx.id);
                                }
                              },
                              itemBuilder: (context) {
                                return [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit, size: 18),
                                        SizedBox(width: 8),
                                        Text("Edit"),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(Icons.delete, size: 18),
                                        SizedBox(width: 8),
                                        Text("Delete"),
                                      ],
                                    ),
                                  ),
                                ];
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _infoRow(
                          Icons.shopping_cart,
                          "Product ID",
                          tx.productId?.toString() ?? "-",
                        ),
                        _infoRow(
                          Icons.numbers,
                          "Quantity",
                          tx.quantity?.toString() ?? "-",
                        ),
                        _infoRow(
                          Icons.payments,
                          "Total Price",
                          "Rp ${tx.totalPrice ?? 0}",
                        ),
                        _infoRow(Icons.calendar_month, "Date", dateStr),
                        const Spacer(),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color.fromARGB(255, 4, 133, 231),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            onPressed: () async {
                              bool? result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      TransactionFormScreen(transaction: tx),
                                ),
                              );
                              if (result == true) fetchTransactions();
                            },
                            child: const Text(
                              "View Details",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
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
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _applyFilters();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Transactions"),
        backgroundColor: const Color.fromARGB(255, 4, 133, 231),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_alt_outlined),
            onPressed: _pickDateRange,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchTransactions,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 4, 133, 231),
        child: const Icon(Icons.add),
        onPressed: () async {
          bool? result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TransactionFormScreen()),
          );
          if (result == true) fetchTransactions();
        },
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search buyer...",
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (value) => setState(() => searchQuery = value),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 4, 133, 231),
                  ),
                  onPressed: _pickDateRange,
                  icon: const Icon(Icons.date_range),
                  label: const Text("Range"),
                ),
              ],
            ),
          ),
          if (filterRange != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Row(
                children: [
                  Chip(
                    backgroundColor: Colors.teal.shade50,
                    label: Text(
                      "Filter: ${DateFormat.yMMMd().format(filterRange!.start)} → ${DateFormat.yMMMd().format(filterRange!.end)}",
                    ),
                    deleteIcon: const Icon(Icons.close),
                    onDeleted: () => setState(() => filterRange = null),
                  ),
                  const SizedBox(width: 10),
                  TextButton(
                    onPressed: () => setState(() => filterRange = null),
                    child: const Text("Clear Filter"),
                  ),
                ],
              ),
            ),
          Expanded(
            child: loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.receipt_long, size: 48, color: Colors.grey),
                        SizedBox(height: 8),
                        Text(
                          "No transactions found",
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  )
                : _buildResponsiveGrid(filtered),
          ),
        ],
      ),
    );
  }
}
