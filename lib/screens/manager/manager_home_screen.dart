import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../app/routes.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/role_constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chatbot_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/report_provider.dart';
import '../../providers/restock_provider.dart';
import '../../providers/staff_provider.dart';
import '../../widgets/chatbot/chatbot_button.dart';
import '../../widgets/common/add_product_button.dart';
import '../../widgets/common/app_logo.dart';
import '../../widgets/common/notification_bell.dart';
import '../../widgets/common/role_badge.dart';
import 'analytics_chart_screen.dart';
import 'daily_report_screen.dart';
import 'manager_dashboard_screen.dart';
import 'restock_approval_screen.dart';
import 'staff_management_screen.dart';

class ManagerHomeScreen extends StatefulWidget {
  const ManagerHomeScreen({super.key});

  @override
  State<ManagerHomeScreen> createState() => _ManagerHomeScreenState();
}

class _ManagerHomeScreenState extends State<ManagerHomeScreen> {
  static const int dashboardIndex = 0;
  static const int restockIndex = 2;

  int currentIndex = dashboardIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
      context.read<RestockProvider>().load();
      context.read<ReportProvider>().load();
      context.read<StaffProvider>().load();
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
    final pendingRestock = context.watch<RestockProvider>().pendingCount;
    final pendingReports = context.watch<ReportProvider>().pendingValidationCount;

    return Scaffold(
      backgroundColor: AppColors.background,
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
            const RoleBadge(role: RoleConstants.manager),
          ],
        ),
        actions: [
          const NotificationBell(),
          if (currentIndex != dashboardIndex) const ChatbotButton(),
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
        children: [
          ManagerDashboardScreen(
            onOpenRestock: () => setState(() => currentIndex = restockIndex),
          ),
          const AnalyticsChartScreen(),
          const RestockApprovalScreen(),
          const DailyReportScreen(),
          const StaffManagementScreen(),
        ],
      ),
      floatingActionButton:
          currentIndex == dashboardIndex ? const AddProductButton() : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) => setState(() => currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: 'Analitik',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingRestock > 0,
              label: Text('$pendingRestock'),
              child: const Icon(Icons.assignment_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingRestock > 0,
              label: Text('$pendingRestock'),
              child: const Icon(Icons.assignment),
            ),
            label: 'Restock',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: pendingReports > 0,
              label: Text('$pendingReports'),
              child: const Icon(Icons.fact_check_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: pendingReports > 0,
              label: Text('$pendingReports'),
              child: const Icon(Icons.fact_check),
            ),
            label: 'Laporan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups),
            label: 'Staf',
          ),
        ],
      ),
    );
  }
}