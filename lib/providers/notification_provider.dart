import 'package:flutter/foundation.dart';

import '../core/constants/role_constants.dart';
import '../core/utils/currency_formatter.dart';
import '../models/notification_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import 'auth_provider.dart';
import 'pos_provider.dart';
import 'product_provider.dart';

class NotificationProvider extends ChangeNotifier {
  static const int lowStockThreshold = 5;
  static const int maxItems = 100;

  final ProductProvider _productProvider;
  final PosProvider _posProvider;
  final AuthProvider _authProvider;

  final List<NotificationModel> _items = [];
  final Map<int, int> _stockSnapshot = {};
  UserRole? _currentRole;
  String? _lastTransactionId;
  bool _transactionsReady = false;
  int _counter = 0;

  NotificationProvider({
    required ProductProvider productProvider,
    required PosProvider posProvider,
    required AuthProvider authProvider,
  })  : _productProvider = productProvider,
        _posProvider = posProvider,
        _authProvider = authProvider {
    _currentRole = _authProvider.user?.role;
    _productProvider.addListener(_onProductsChanged);
    _posProvider.addListener(_onTransactionsChanged);
    _authProvider.addListener(_onAuthChanged);
    _onProductsChanged();
    _onTransactionsChanged();
  }

  @override
  void dispose() {
    _productProvider.removeListener(_onProductsChanged);
    _posProvider.removeListener(_onTransactionsChanged);
    _authProvider.removeListener(_onAuthChanged);
    super.dispose();
  }

  List<NotificationModel> get notifications {
    final role = _currentRole;
    if (role == null) return const [];
    return List<NotificationModel>.unmodifiable(
      _items.where((item) => item.targetRole == role),
    );
  }

  int get unreadCount {
    final role = _currentRole;
    if (role == null) return 0;
    return _items.where((item) => item.targetRole == role && !item.isRead).length;
  }

  bool get hasUnread => unreadCount > 0;

  void addNotification({
    required String title,
    required String message,
    required NotificationType type,
    required UserRole targetRole,
    int? productId,
  }) {
    _add(
      title: title,
      message: message,
      type: type,
      targetRole: targetRole,
      productId: productId,
    );
    notifyListeners();
  }

  void markAsRead(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1 || _items[index].isRead) return;
    _items[index] = _items[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllAsRead() {
    final role = _currentRole;
    if (role == null) return;
    var changed = false;
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      if (item.targetRole == role && !item.isRead) {
        _items[i] = item.copyWith(isRead: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void clearNotifications() {
    final role = _currentRole;
    if (role == null) return;
    final before = _items.length;
    _items.removeWhere((item) => item.targetRole == role);
    if (_items.length != before) notifyListeners();
  }

  void _add({
    required String title,
    required String message,
    required NotificationType type,
    required UserRole targetRole,
    int? productId,
  }) {
    _counter++;
    final now = DateTime.now();
    _items.insert(
      0,
      NotificationModel(
        id: 'ntf-${now.microsecondsSinceEpoch}-$_counter',
        title: title,
        message: message,
        type: type,
        targetRole: targetRole,
        timestamp: now,
        productId: productId,
      ),
    );
    if (_items.length > maxItems) {
      _items.removeRange(maxItems, _items.length);
    }
  }

  void _onAuthChanged() {
    final role = _authProvider.user?.role;
    if (role == _currentRole) return;
    _currentRole = role;
    notifyListeners();
  }

  void _onProductsChanged() {
    final products = _productProvider.products;
    if (products.isEmpty) return;

    if (_stockSnapshot.isEmpty) {
      for (final product in products) {
        _stockSnapshot[product.id] = product.stock;
      }
      return;
    }

    var changed = false;
    for (final product in products) {
      final previous = _stockSnapshot[product.id];
      _stockSnapshot[product.id] = product.stock;
      if (previous == null || previous == product.stock) continue;
      if (product.stock < previous) {
        _handleDecrease(product);
      } else {
        _handleIncrease(product, previous);
      }
      changed = true;
    }
    if (changed) notifyListeners();
  }

    void _handleDecrease(ProductModel product) {
    final stock = product.stock;
    if (stock > product.minStock) return;
    final empty = stock <= 0;

    for (final role in const [UserRole.gudang, UserRole.manager]) {
      final isGudang = role == UserRole.gudang;
      final String message;
      if (empty) {
        message = isGudang
            ? '${product.name} sudah habis setelah penjualan. Segera ajukan restock.'
            : '${product.name} sudah habis. Pantau atau percepat persetujuan restock.';
      } else {
        message = isGudang
            ? 'Stok ${product.name} tinggal $stock unit (batas minimum ${product.minStock}). Segera ajukan restock.'
            : 'Stok ${product.name} tinggal $stock unit (batas minimum ${product.minStock}). Siapkan persetujuan restock.';
      }

      _items.removeWhere(
        (item) =>
            item.targetRole == role &&
            item.productId == product.id &&
            !item.isRead &&
            (item.type == NotificationType.lowStock ||
                item.type == NotificationType.outOfStock),
      );
      _add(
        title: empty
            ? 'Stok habis: ${product.name}'
            : 'Stok menipis: ${product.name}',
        message: message,
        type: empty ? NotificationType.outOfStock : NotificationType.lowStock,
        targetRole: role,
        productId: product.id,
      );
    }
  }

  void _handleIncrease(ProductModel product, int previous) {
    final added = product.stock - previous;
    _add(
      title: 'Barang masuk: ${product.name}',
      message: 'Stok bertambah $added unit, kini ${product.stock} unit.',
      type: NotificationType.restockSuccess,
      targetRole: UserRole.manager,
      productId: product.id,
    );
    _add(
      title: 'Restock berhasil',
      message:
          'Stok ${product.name} bertambah $added unit menjadi ${product.stock} unit.',
      type: NotificationType.restockSuccess,
      targetRole: UserRole.gudang,
      productId: product.id,
    );
  }

  void _onTransactionsChanged() {
    final list = _posProvider.transactions;
    if (list.isEmpty) return;
    final latest = list.first;

    if (!_transactionsReady) {
      _transactionsReady = true;
      _lastTransactionId = latest.id;
      return;
    }
    if (latest.id == _lastTransactionId) return;

    _lastTransactionId = latest.id;
    _add(
      title: 'Transaksi berhasil',
      message:
          '${latest.id} • ${latest.itemCount} item • ${rupiah(latest.total)} via ${latest.paymentMethod.label}',
      type: NotificationType.transactionSuccess,
      targetRole: UserRole.kasir,
    );
    notifyListeners();
  }
}