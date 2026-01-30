import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../models/category.dart';
import '../../models/product.dart';
import '../../models/transaction.dart';
import '../../services/api_service.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  DateTime? startDate;
  DateTime? endDate;

  bool loading = true;

  List<CategoryModel> categories = [];
  List<ProductModel> products = [];
  List<TransactionModel> transactions = [];

  List<TransactionModel> filtered = [];

  double totalPendapatan = 0;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    loading = true;
    setState(() {});

    categories = await ApiService.getCategories();
    products = await ApiService.getProducts();
    transactions = await ApiService.getTransactions();

    applyFilter();
  }

  void applyFilter() {
    filtered = transactions;

    if (startDate != null) {
      filtered = filtered.where((t) {
        final d = DateTime.tryParse(t.saleDate ?? "");
        return d != null &&
            d.isAfter(startDate!.subtract(const Duration(days: 1)));
      }).toList();
    }

    if (endDate != null) {
      filtered = filtered.where((t) {
        final d = DateTime.tryParse(t.saleDate ?? "");
        return d != null && d.isBefore(endDate!.add(const Duration(days: 1)));
      }).toList();
    }

    totalPendapatan = filtered.fold(0, (sum, t) => sum + t.totalPrice);

    loading = false;
    setState(() {});
  }

  Future<void> pickDate(bool isStart) async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDate: DateTime.now(),
    );

    if (picked != null) {
      if (isStart) {
        startDate = picked;
      } else {
        endDate = picked;
      }
      applyFilter();
    }
  }

  // ================= PDF GENERATOR ===================
  Future<void> exportToPdf() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (context) {
          return pw.Padding(
            padding: const pw.EdgeInsets.all(24),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  "Laporan Penjualan",
                  style: pw.TextStyle(
                    fontSize: 22,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  "Periode: ${startDate != null ? DateFormat('dd MMM yyyy').format(startDate!) : '-'}"
                  " s/d "
                  "${endDate != null ? DateFormat('dd MMM yyyy').format(endDate!) : '-'}",
                ),
                pw.SizedBox(height: 16),
                pw.Text(
                  "Total Pendapatan: Rp ${totalPendapatan.toStringAsFixed(0)}",
                  style: pw.TextStyle(
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 16),
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      decoration: const pw.BoxDecoration(
                        color: PdfColors.grey300,
                      ),
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text("Produk"),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text("Qty"),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text("Total"),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(6),
                          child: pw.Text("Tanggal"),
                        ),
                      ],
                    ),
                    ...filtered.map((t) {
                      final product = products.firstWhere(
                        (p) => p.id == t.productId,
                        orElse: () => ProductModel(name: 'Unknown'),
                      );

                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(product.name),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(t.quantity.toString()),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(
                              "Rp ${t.totalPrice.toStringAsFixed(0)}",
                            ),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(6),
                            child: pw.Text(t.saleDate ?? ""),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  // =================== UI IMPROVED ==========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F5F7),

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Laporan Penjualan",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: Colors.black87),
            tooltip: "Export ke PDF",
            onPressed: exportToPdf,
          ),
        ],
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator(color: Colors.black))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildFilterCard(),
                  const SizedBox(height: 16),
                  _buildSummaryCard(),
                  const SizedBox(height: 12),
                  Expanded(child: _buildTransactionList()),
                ],
              ),
            ),
    );
  }

  // ================= FILTER CARD (iOS Style) ================

  Widget _buildFilterCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _datePickerButton(
                  label: "Start Date",
                  date: startDate,
                  onTap: () => pickDate(true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _datePickerButton(
                  label: "End Date",
                  date: endDate,
                  onTap: () => pickDate(false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _datePickerButton({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xffF2F2F7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.black54),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date == null ? label : DateFormat('dd MMM yyyy').format(date),
                style: const TextStyle(fontSize: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SUMMARY CARD (iOS Dashboard Style) ===============

  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            "Total Pendapatan",
            style: TextStyle(fontSize: 16, color: Colors.black87),
          ),
          Text(
            "Rp ${totalPendapatan.toStringAsFixed(0)}",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  // ================= TRANSACTION LIST (Premium List) ===============

  Widget _buildTransactionList() {
    if (filtered.isEmpty) {
      return const Center(
        child: Text(
          "Tidak ada data",
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.separated(
      itemCount: filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final t = filtered[index];
        final product = products.firstWhere(
          (p) => p.id == t.productId,
          orElse: () => ProductModel(name: 'Unknown'),
        );

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left info
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Qty: ${t.quantity}",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "Rp ${t.totalPrice.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    t.saleDate ?? "",
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
