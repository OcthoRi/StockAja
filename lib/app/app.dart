import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/storage/session_storage.dart';
import '../providers/auth_provider.dart';
import '../providers/pos_provider.dart';
import '../providers/product_provider.dart';
import '../providers/restock_provider.dart';
import '../services/auth_service.dart';
import '../services/product_service.dart';
import '../services/restock_service.dart';
import '../services/transaction_service.dart';
import 'routes.dart';
import 'theme.dart';

class StockAjaApp extends StatelessWidget {
  const StockAjaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>(
          create: (_) => AuthProvider(
            authService: AuthService(),
            sessionStorage: SessionStorage(),
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(productService: ProductService()),
        ),
        ChangeNotifierProvider<PosProvider>(
          create: (context) => PosProvider(
            productProvider: context.read<ProductProvider>(),
            transactionService: TransactionService(),
          ),
        ),
        ChangeNotifierProvider<RestockProvider>(
          create: (context) => RestockProvider(
            restockService: RestockService(),
            productProvider: context.read<ProductProvider>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialRoute: AppRoutes.splash,
        routes: AppRoutes.table,
      ),
    );
  }
}