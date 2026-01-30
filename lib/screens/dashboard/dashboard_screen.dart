// import 'package:flutter/material.dart';
// import 'package:fl_chart/fl_chart.dart';

// // Import screens
// import '../categories/category_list.dart';
// import '../products/product_list.dart';
// import '../transactions/transaction_list.dart';
// import '../report/report_screen.dart';
// import '../users/users_list.dart';
// import '../../services/api_service.dart';
// import '../../models/dashboard_model.dart';
// import '../../models/transaction.dart';

// class DashboardScreen extends StatefulWidget {
//   const DashboardScreen({super.key});

//   @override
//   State<DashboardScreen> createState() => _DashboardScreenState();
// }

// class _DashboardScreenState extends State<DashboardScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   Animation<double>? _fade;

//   DashboardModel? dashboardData;
//   List<TransactionModel> latestTransactions = [];
//   List<FlSpot> weeklySpots = [];

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 650),
//     );
//     _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
//     _controller.forward();

//     fetchDashboardData();
//   }

//   Future<void> fetchDashboardData() async {
//     final dash = await ApiService.getDashboard();
//     final transactions = await ApiService.getTransactions(); // ambil semua
//     final weeklySales = await ApiService.getWeeklySales();

//     setState(() {
//       dashboardData = dash;
//       latestTransactions = transactions.take(5).toList();
//       weeklySpots = List.generate(
//         weeklySales.length,
//         (index) => FlSpot(index.toDouble(), weeklySales[index]),
//       );
//     });
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   String _formattedDate() {
//     final now = DateTime.now();
//     const months = [
//       'Jan',
//       'Feb',
//       'Mar',
//       'Apr',
//       'Mei',
//       'Jun',
//       'Jul',
//       'Agu',
//       'Sep',
//       'Okt',
//       'Nov',
//       'Des',
//     ];
//     return '${now.day} ${months[now.month - 1]} ${now.year}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: _buildDrawer(context),
//       body: SafeArea(
//         child: (_fade == null)
//             ? const Center(child: CircularProgressIndicator())
//             : FadeTransition(
//                 opacity: _fade!,
//                 child: _dashboardContent(context),
//               ),
//       ),
//     );
//   }

//   Widget _dashboardContent(BuildContext context) {
//     return LayoutBuilder(
//       builder: (context, c) {
//         final bool isTablet = c.maxWidth > 700;

//         return SingleChildScrollView(
//           child: Column(
//             children: [
//               _headerSection(context),
//               const SizedBox(height: 20),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Wrap(
//                   spacing: 16,
//                   runSpacing: 16,
//                   children: [
//                     SizedBox(
//                       width: isTablet ? 330 : double.infinity,
//                       child: _kpiCard(
//                         'Total Penjualan',
//                         'Rp ${dashboardData?.totalRevenue.toStringAsFixed(0) ?? 0}',
//                         Icons.attach_money,
//                         Colors.green,
//                       ),
//                     ),
//                     SizedBox(
//                       width: isTablet ? 330 : double.infinity,
//                       child: _kpiCard(
//                         'Transaksi',
//                         '${dashboardData?.totalTransactions ?? 0}',
//                         Icons.receipt_long,
//                         Colors.orange,
//                       ),
//                     ),
//                     SizedBox(
//                       width: isTablet ? 330 : double.infinity,
//                       child: _kpiCard(
//                         'Produk',
//                         '${dashboardData?.totalProducts ?? 0}',
//                         Icons.shopping_bag,
//                         Colors.blue,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Flex(
//                   direction: isTablet ? Axis.horizontal : Axis.vertical,
//                   children: [
//                     Expanded(child: _chartCard()),
//                     SizedBox(
//                       height: isTablet ? 0 : 16,
//                       width: isTablet ? 16 : 0,
//                     ),
//                     Expanded(
//                       child: Column(
//                         children: [
//                           _menuTile(
//                             Icons.person,
//                             'Users',
//                             Colors.blue,
//                             '/users',
//                           ),
//                           const SizedBox(height: 12),
//                           _menuTile(
//                             Icons.shopping_bag,
//                             'Products',
//                             Colors.green,
//                             '/products',
//                           ),
//                           const SizedBox(height: 12),
//                           _menuTile(
//                             Icons.receipt_long,
//                             'Transactions',
//                             Colors.orange,
//                             '/transactions',
//                           ),
//                           const SizedBox(height: 12),
//                           _menuTile(
//                             Icons.bar_chart,
//                             'Reports',
//                             Colors.purple,
//                             '/report',
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: _activityCard(),
//               ),
//               const SizedBox(height: 30),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // ===================================================================
//   // HEADER
//   // ===================================================================
//   Widget _headerSection(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
//       ),
//       child: Row(
//         children: [
//           GestureDetector(
//             onTap: () => Scaffold.of(context).openDrawer(),
//             child: Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: Colors.white24,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: const Icon(Icons.menu, color: Colors.white, size: 26),
//             ),
//           ),
//           const SizedBox(width: 12),
//           const Expanded(
//             child: Text(
//               'Style Hub',
//               style: TextStyle(
//                 fontSize: 20,
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Column(
//             children: [
//               const CircleAvatar(
//                 radius: 19,
//                 backgroundColor: Colors.white,
//                 child: Icon(Icons.person, color: Color(0xFF3B82F6)),
//               ),
//               const SizedBox(height: 6),
//               Text(
//                 _formattedDate(),
//                 style: const TextStyle(color: Colors.white70, fontSize: 12),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ===================================================================
//   // KPI CARD
//   // ===================================================================
//   Widget _kpiCard(String label, String value, IconData icon, Color color) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: 10,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: color.withOpacity(0.12),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Icon(icon, color: color, size: 26),
//           ),
//           const SizedBox(width: 14),
//           Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(label, style: const TextStyle(color: Colors.black54)),
//               const SizedBox(height: 4),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 18,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   // ===================================================================
//   // CHART
//   // ===================================================================
//   Widget _chartCard() {
//     return Container(
//       height: 240,
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.07),
//             blurRadius: 10,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Penjualan Mingguan',
//             style: TextStyle(fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 6),
//           Expanded(
//             child: LineChart(
//               LineChartData(
//                 gridData: FlGridData(
//                   show: true,
//                   horizontalInterval: 50,
//                   getDrawingHorizontalLine: (v) => FlLine(
//                     color: Colors.grey.withOpacity(0.12),
//                     strokeWidth: 1,
//                   ),
//                 ),
//                 titlesData: FlTitlesData(
//                   leftTitles: AxisTitles(
//                     sideTitles: SideTitles(showTitles: true),
//                   ),
//                   bottomTitles: AxisTitles(
//                     sideTitles: SideTitles(
//                       showTitles: true,
//                       reservedSize: 28,
//                       getTitlesWidget: (value, meta) {
//                         const days = [
//                           'Mon',
//                           'Tue',
//                           'Wed',
//                           'Thu',
//                           'Fri',
//                           'Sat',
//                           'Sun',
//                         ];
//                         int idx = value.toInt();
//                         if (idx >= 0 && idx < days.length)
//                           return Text(
//                             days[idx],
//                             style: const TextStyle(
//                               fontSize: 11,
//                               color: Colors.black54,
//                             ),
//                           );
//                         return const SizedBox();
//                       },
//                     ),
//                   ),
//                 ),
//                 borderData: FlBorderData(show: false),
//                 minX: 0,
//                 maxX: 6,
//                 minY: 0,
//                 maxY: weeklySpots.isNotEmpty
//                     ? weeklySpots
//                               .map((e) => e.y)
//                               .reduce((a, b) => a > b ? a : b) +
//                           50
//                     : 250,
//                 lineBarsData: [
//                   LineChartBarData(
//                     spots: weeklySpots.isNotEmpty
//                         ? weeklySpots
//                         : [FlSpot(0, 0)],
//                     isCurved: true,
//                     barWidth: 3,
//                     color: Colors.indigo,
//                     dotData: FlDotData(show: true),
//                     belowBarData: BarAreaData(
//                       show: true,
//                       color: Colors.indigo.withOpacity(0.12),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ===================================================================
//   // MENU TILE
//   // ===================================================================
//   Widget _menuTile(IconData icon, String title, Color color, String route) {
//     return Material(
//       color: Colors.white,
//       borderRadius: BorderRadius.circular(14),
//       elevation: 3,
//       child: InkWell(
//         borderRadius: BorderRadius.circular(14),
//         onTap: () => Navigator.pushNamed(context, route),
//         child: Container(
//           padding: const EdgeInsets.all(14),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.12),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Icon(icon, color: color),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   title,
//                   style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//               ),
//               const Icon(Icons.chevron_right, color: Colors.black38),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   // ===================================================================
//   // ACTIVITY
//   // ===================================================================
//   Widget _activityCard() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.07),
//             blurRadius: 10,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Aktivitas Terbaru',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 8),
//           if (latestTransactions.isEmpty)
//             const Text(
//               'Belum ada aktivitas terbaru',
//               style: TextStyle(color: Colors.black54),
//             )
//           else
//             ...latestTransactions.map(
//               (tx) => ListTile(
//                 contentPadding: EdgeInsets.zero,
//                 title: Text(tx.buyerName ?? 'Anonim'),
//                 subtitle: Text('Rp ${tx.totalPrice} - ${tx.saleDate ?? ''}'),
//                 trailing: Text('Qty: ${tx.quantity}'),
//               ),
//             ),
//         ],
//       ),
//     );
//   }

//   // ===================================================================
//   // DRAWER
//   // ===================================================================
//   Drawer _buildDrawer(BuildContext context) {
//     return Drawer(
//       child: ListView(
//         children: [
//           DrawerHeader(
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
//               ),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: const [
//                 CircleAvatar(
//                   radius: 25,
//                   backgroundColor: Colors.white,
//                   child: Icon(Icons.store, color: Color(0xFF3B82F6)),
//                 ),
//                 SizedBox(height: 12),
//                 Text(
//                   'Style Hub',
//                   style: TextStyle(
//                     fontSize: 20,
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 Text('Admin POS', style: TextStyle(color: Colors.white70)),
//               ],
//             ),
//           ),
//           _drawerItem(Icons.dashboard, 'Dashboard', '/'),
//           _drawerItem(Icons.person, 'Users', '/users'),
//           _drawerItem(Icons.shopping_bag, 'Products', '/products'),
//           _drawerItem(Icons.receipt_long, 'Transactions', '/transactions'),
//           _drawerItem(Icons.bar_chart, 'Reports', '/report'),
//           const Divider(),
//           _drawerItem(Icons.settings, 'Settings', '/'),
//         ],
//       ),
//     );
//   }

//   Widget _drawerItem(IconData icon, String title, String route) {
//     return ListTile(
//       leading: Icon(icon, color: Colors.indigo),
//       title: Text(title),
//       onTap: () {
//         Navigator.pop(context);
//         if (route != '/') Navigator.pushNamed(context, route);
//       },
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

// Import screens
import '../categories/category_list.dart';
import '../products/product_list.dart';
import '../transactions/transaction_list.dart';
import '../report/report_screen.dart';
import '../users/users_list.dart';
import '../login/login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  Animation<double>? _fade;

  late Animation<double> _cardsAnimation;
  late Animation<double> _activityAnimation;

  final List<FlSpot> sampleSpots = List.generate(
    7,
    (index) => FlSpot(index.toDouble(), Random().nextInt(200).toDouble() + 50),
  );

  final List<Map<String, dynamic>> activities = [
    {
      'icon': Icons.shopping_bag,
      'title': 'Order baru',
      'time': '2 menit lalu',
      'color': Colors.green,
    },
    {
      'icon': Icons.person_add,
      'title': 'User baru',
      'time': '15 menit lalu',
      'color': Colors.blue,
    },
    {
      'icon': Icons.receipt_long,
      'title': 'Transaksi sukses',
      'time': '1 jam lalu',
      'color': Colors.orange,
    },
    {
      'icon': Icons.error,
      'title': 'Transaksi gagal',
      'time': '2 jam lalu',
      'color': Colors.red,
    },
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

    _cardsAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
    );

    _activityAnimation = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _formattedDate() {
    final now = DateTime.now();
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return '${now.day} ${months[now.month - 1]} ${now.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: _buildDrawer(context),
      body: SafeArea(
        child: (_fade == null)
            ? const Center(child: CircularProgressIndicator())
            : FadeTransition(
                opacity: _fade!,
                child: _dashboardContent(context),
              ),
      ),
    );
  }

  Widget _dashboardContent(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final bool isTablet = c.maxWidth > 700;

        return SingleChildScrollView(
          child: Column(
            children: [
              _headerSection(context),
              const SizedBox(height: 20),

              // Animated KPI Cards with staggered effect
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: List.generate(4, (i) {
                    final kpiData = [
                      [
                        'Total Penjualan',
                        'Rp 4.250.000',
                        Icons.attach_money,
                        Colors.green,
                        12,
                      ],
                      [
                        'Transaksi',
                        '120',
                        Icons.receipt_long,
                        Colors.orange,
                        -5,
                      ],
                      ['Produk', '58', Icons.shopping_bag, Colors.blue, 8],
                      ['Pelanggan', '42', Icons.people, Colors.purple, 0],
                    ][i];

                    return AnimatedBuilder(
                      animation: _cardsAnimation,
                      builder: (context, child) {
                        double progress = (_cardsAnimation.value - i * 0.1)
                            .clamp(0.0, 1.0);
                        return Opacity(
                          opacity: progress,
                          child: Transform.scale(
                            scale: 0.9 + progress * 0.1,
                            child: child,
                          ),
                        );
                      },
                      child: SizedBox(
                        width: isTablet ? 330 : double.infinity,
                        child: _kpiCard(
                          kpiData[0] as String,
                          kpiData[1] as String,
                          kpiData[2] as IconData,
                          kpiData[3] as Color,
                          change: (kpiData[4] as int).toDouble(),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Flex(
                  direction: isTablet ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _chartCard()),
                    SizedBox(
                      height: isTablet ? 0 : 16,
                      width: isTablet ? 16 : 0,
                    ),
                    Expanded(
                      child: Column(
                        children: [
                          _menuTile(
                            Icons.person,
                            'Users',
                            Colors.blue,
                            '/users',
                            badgeCount: 3,
                          ),
                          const SizedBox(height: 12),
                          _menuTile(
                            Icons.shopping_bag,
                            'Products',
                            Colors.green,
                            '/products',
                          ),
                          const SizedBox(height: 12),
                          _menuTile(
                            Icons.receipt_long,
                            'Transactions',
                            Colors.orange,
                            '/transactions',
                            badgeCount: 5,
                          ),
                          const SizedBox(height: 12),
                          _menuTile(
                            Icons.bar_chart,
                            'Reports',
                            Colors.purple,
                            '/report',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Animated Activity Card with staggered ListTile
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: AnimatedBuilder(
                  animation: _activityAnimation,
                  builder: (context, child) {
                    return Opacity(
                      opacity: _activityAnimation.value,
                      child: Transform.scale(
                        scale: 0.9 + _activityAnimation.value * 0.1,
                        child: child,
                      ),
                    );
                  },
                  child: _activityCard(staggered: true),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  Widget _headerSection(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Builder(
            builder: (context) {
              return GestureDetector(
                onTap: () => Scaffold.of(context).openDrawer(),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.menu, color: Colors.white, size: 26),
                ),
              );
            },
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              'Style Hub',
              style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Row(
            children: [
              Stack(
                children: [
                  const Icon(
                    Icons.notifications,
                    color: Colors.white,
                    size: 28,
                  ),
                  Positioned(
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        '3',
                        style: TextStyle(color: Colors.white, fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Column(
                children: [
                  const CircleAvatar(
                    radius: 19,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, color: Color(0xFF3B82F6)),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formattedDate(),
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _kpiCard(
    String label,
    String value,
    IconData icon,
    Color color, {
    double? change,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.1), color.withOpacity(0.2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 4),
              Row(
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (change != null) ...[
                    const SizedBox(width: 6),
                    Icon(
                      change >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                      size: 16,
                      color: change >= 0 ? Colors.green : Colors.red,
                    ),
                    Text(
                      '${change.abs()}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: change >= 0 ? Colors.green : Colors.red,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _chartCard() {
    return Container(
      height: 240,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Penjualan Mingguan',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 50,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: Colors.grey.withOpacity(0.12),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        const days = [
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                          'Sun',
                        ];
                        int idx = value.toInt();
                        if (idx >= 0 && idx < days.length)
                          return Text(
                            days[idx],
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.black54,
                            ),
                          );
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minX: 0,
                maxX: 6,
                minY: 0,
                maxY: 250,
                lineBarsData: [
                  LineChartBarData(
                    spots: sampleSpots,
                    isCurved: true,
                    barWidth: 3,
                    color: Colors.indigo,
                    dotData: FlDotData(show: true),
                    belowBarData: BarAreaData(
                      show: true,
                      color: Colors.indigo.withOpacity(0.12),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menuTile(
    IconData icon,
    String title,
    Color color,
    String route, {
    int? badgeCount,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      elevation: 3,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => Navigator.pushNamed(context, route),
        child: Container(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (badgeCount != null && badgeCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              const Icon(Icons.chevron_right, color: Colors.black38),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activityCard({bool staggered = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Aktivitas Terbaru',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Column(
            children: List.generate(activities.length, (i) {
              final a = activities[i];
              if (!staggered) {
                return _buildActivityTile(a);
              }
              return AnimatedBuilder(
                animation: _activityAnimation,
                builder: (context, child) {
                  double progress = (_activityAnimation.value - i * 0.1).clamp(
                    0.0,
                    1.0,
                  );
                  return Opacity(
                    opacity: progress,
                    child: Transform.translate(
                      offset: Offset(0, (1 - progress) * 20),
                      child: child,
                    ),
                  );
                },
                child: _buildActivityTile(a),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityTile(Map<String, dynamic> a) {
    return ListTile(
      leading: CircleAvatar(
        radius: 18,
        backgroundColor: a['color'].withOpacity(0.2),
        child: Icon(a['icon'], color: a['color']),
      ),
      title: Text(a['title']),
      subtitle: Text(
        a['time'],
        style: const TextStyle(fontSize: 12, color: Colors.black54),
      ),
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 0),
    );
  }

  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF60A5FA)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.store, color: Color(0xFF3B82F6)),
                ),
                SizedBox(height: 12),
                Text(
                  'Style Hub',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text('Admin POS', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          _drawerItem(Icons.dashboard, 'Dashboard', '/'),
          _drawerItem(Icons.person, 'Users', '/users'),
          _drawerItem(Icons.shopping_bag, 'Products', '/products'),
          _drawerItem(Icons.receipt_long, 'Transactions', '/transactions'),
          _drawerItem(Icons.bar_chart, 'Reports', '/report'),
          const Divider(),
          _drawerItem(Icons.door_front_door_outlined, 'Logout', '/login'),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String route) {
  return ListTile(
    leading: Icon(icon, color: Colors.indigo),
    title: Text(title),
    onTap: () async {
      Navigator.pop(context);

      // ==== LOGOUT HANDLING ====
      if (title == "Logout") {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear(); // hapus session

        Navigator.pushNamedAndRemoveUntil(
          context,
          '/login',
          (route) => false, // hapus semua halaman sebelumnya
        );
        return;
      }

      // ==== NAVIGASI MENU BIASA ====
      if (route != '/') {
        Navigator.pushNamed(context, route);
      }
    },
  );
}

}
