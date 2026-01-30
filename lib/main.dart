import 'package:flutter/material.dart';
import 'screens/login/login_screen.dart';
import 'screens/dashboard/dashboard_screen.dart';
import 'screens/categories/category_list.dart';
import 'screens/products/product_list.dart';
import 'screens/transactions/transaction_list.dart';
import 'screens/report/report_screen.dart';
import 'screens/users/users_list.dart';

void main() {
  runApp(const POSMobileApp());
}

class POSMobileApp extends StatelessWidget {
  const POSMobileApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Mobile',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFFAFBFF),
        useMaterial3: true,
      ), 
      home: const LoginScreen(), // mulai dari login
      routes: {
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/categories': (context) => const CategoryListScreen(),
        '/products': (context) => const ProductListScreen(),
        '/transactions': (context) => const TransactionListScreen(),
        '/report': (context) => const ReportScreen(),
        '/users': (context) => const UsersListScreen(),
      },
    );
  }
}
