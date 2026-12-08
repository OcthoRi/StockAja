import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/storage/session_storage.dart';
import '../providers/auth_provider.dart';
import '../providers/chatbot_provider.dart';
import '../providers/notification_provider.dart';
import '../providers/pos_provider.dart';
import '../providers/product_provider.dart';
import '../providers/report_provider.dart';
import '../providers/restock_provider.dart';
import '../providers/staff_provider.dart';
import '../services/auth_service.dart';
import '../services/chatbot_service.dart';
import '../services/product_service.dart';
import '../services/report_service.dart';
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
        Provider<AuthService>(create: (_) => AuthService()),
        Provider<TransactionService>(create: (_) => TransactionService()),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(
            authService: context.read<AuthService>(),
            sessionStorage: SessionStorage(),
          ),
        ),
        ChangeNotifierProvider<ProductProvider>(
          create: (_) => ProductProvider(productService: ProductService()),
        ),
        ChangeNotifierProvider<PosProvider>(
          create: (context) => PosProvider(
            productProvider: context.read<ProductProvider>(),
            transactionService: context.read<TransactionService>(),
          ),
        ),
        ChangeNotifierProvider<RestockProvider>(
          create: (context) => RestockProvider(
            restockService: RestockService(),
            productProvider: context.read<ProductProvider>(),
          ),
        ),
        ChangeNotifierProvider<ReportProvider>(
          create: (context) => ReportProvider(
            reportService: ReportService(
              transactionService: context.read<TransactionService>(),
            ),
          ),
        ),
        ChangeNotifierProvider<StaffProvider>(
          create: (context) => StaffProvider(
            authService: context.read<AuthService>(),
          ),
        ),
        ChangeNotifierProvider<ChatbotProvider>(
          create: (context) => ChatbotProvider(
            chatbotService: ChatbotService(),
            productProvider: context.read<ProductProvider>(),
            restockProvider: context.read<RestockProvider>(),
            reportProvider: context.read<ReportProvider>(),
          ),
        ),
        ChangeNotifierProvider<NotificationProvider>(
          lazy: false,
          create: (context) => NotificationProvider(
            productProvider: context.read<ProductProvider>(),
            posProvider: context.read<PosProvider>(),
            authProvider: context.read<AuthProvider>(),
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