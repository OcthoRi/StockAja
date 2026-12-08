import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/role_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chatbot_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/restock_provider.dart';
import '../../widgets/chatbot/chatbot_button.dart';
import '../../widgets/common/add_product_button.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/notification_bell.dart';
import '../../widgets/common/role_badge.dart';
import 'incoming_goods_screen.dart';
import 'restock_status_screen.dart';
import 'stock_monitoring_screen.dart';

class GudangHomeScreen extends StatefulWidget {
  const GudangHomeScreen({super.key});

  @override
  State<GudangHomeScreen> createState() => _GudangHomeScreenState();
}

class _GudangHomeScreenState extends State<GudangHomeScreen> {
  static const int stockIndex = 0;

  int currentIndex = stockIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
      context.read<RestockProvider>().load();
    });
  }

  Future<void> logout() async {
    final auth = context.read<AuthProvider>();
    final chatbot = context.read<ChatbotProvider>();
    final navigator = Navigator.of(context);
    chatbot.reset();
    await auth.logout();
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final restock = context.watch<RestockProvider>();
    final pending = restock.pendingCount;
    final waiting = restock.awaitingReceipt.length;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        titleSpacing: 16,
        title: Row(
          children: [
            const AppLogo(size: 34),
            const SizedBox(width: 10),
            const Text(
              AppConstants.appName,
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(width: 10),
            const RoleBadge(role: RoleConstants.gudang),
          ],
        ),
        actions: [
          const NotificationBell(),
          const ChatbotButton(),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') logout();
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                enabled: false,
                child: Text(user?.name ?? '-'),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout),
                    SizedBox(width: 12),
                    Text('Keluar'),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: CircleAvatar(
                radius: 16,
                child: Text(user?.initials ?? '?'),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: currentIndex,
        children: const [
          StockMonitoringScreen(),
          RestockStatusScreen(),
          IncomingGoodsScreen(),
        ],
      ),
      floatingActionButton:
          currentIndex == stockIndex ? const AddProductButton() : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => setState(() => currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Stok',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pending > 0,
              label: Text('$pending'),
              child: const Icon(Icons.assignment_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pending > 0,
              label: Text('$pending'),
              child: const Icon(Icons.assignment),
            ),
            label: 'Restock',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: waiting > 0,
              label: Text('$waiting'),
              child: const Icon(Icons.move_to_inbox_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: waiting > 0,
              label: Text('$waiting'),
              child: const Icon(Icons.move_to_inbox),
            ),
            label: 'Barang Masuk',
          ),
        ],
      ),
    );
  }
}