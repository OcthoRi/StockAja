import 'package:flutter/foundation.dart';

import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';
import '../services/product_service.dart';
import '../services/transaction_service.dart';
import 'product_provider.dart';

class PosProvider extends ChangeNotifier {
  final ProductProvider _productProvider;
  final TransactionService _transactionService;

  final Map<int, int> _cart = {};
  List<TransactionModel> _transactions = const [];
  String _selectedCategory = AppConstants.allCategories;
  String _query = '';
  bool _isProcessing = false;
  bool _isHistoryLoading = false;

  PosProvider({
    required ProductProvider productProvider,
    required TransactionService transactionService,
  })  : _productProvider = productProvider,
        _transactionService = transactionService {
    _productProvider.addListener(notifyListeners);
  }

  @override
  void dispose() {
    _productProvider.removeListener(notifyListeners);
    super.dispose();
  }

  String get selectedCategory => _selectedCategory;
  String get query => _query;
  bool get isProcessing => _isProcessing;
  bool get isHistoryLoading => _isHistoryLoading;
  List<TransactionModel> get transactions => _transactions;
  bool get isCartEmpty => _cart.isEmpty;

  List<ProductModel> get visibleProducts {
    final keyword = _query.trim().toLowerCase();
    return _productProvider.products.where((product) {
      final matchCategory = _selectedCategory == AppConstants.allCategories ||
          product.category == _selectedCategory;
      return matchCategory && product.name.toLowerCase().contains(keyword);
    }).toList();
  }

  List<CartItemModel> get cartItems {
    final items = <CartItemModel>[];
    _cart.forEach((id, qty) {
      final product = _productProvider.findById(id);
      if (product != null) {
        items.add(CartItemModel(product: product, qty: qty));
      }
    });
    return items;
  }

  int get totalItems => _cart.values.fold(0, (sum, qty) => sum + qty);

  int get subtotal => cartItems.fold(0, (sum, item) => sum + item.subtotal);

  int get tax => (subtotal * AppConstants.taxRate).round();

  int get total => subtotal + tax;

  int qtyInCart(int productId) => _cart[productId] ?? 0;

  int get todayTransactionCount => _transactions
      .where((transaction) => DateFormatter.isToday(transaction.createdAt))
      .length;

  int get todayRevenue => _transactions
      .where((transaction) => DateFormatter.isToday(transaction.createdAt))
      .fold(0, (sum, transaction) => sum + transaction.total);

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  String? changeQuantity(int productId, int delta) {
    final product = _productProvider.findById(productId);
    if (product == null) return 'Produk tidak ditemukan';
    final next = (_cart[productId] ?? 0) + delta;
    if (next <= 0) {
      _cart.remove(productId);
      notifyListeners();
      return null;
    }
    if (next > product.stock) {
      return product.stock == 0
          ? '${product.name} sedang habis'
          : 'Stok ${product.name} hanya tersisa ${product.stock}';
    }
    _cart[productId] = next;
    notifyListeners();
    return null;
  }

  void removeItem(int productId) {
    _cart.remove(productId);
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  Future<void> loadTransactions() async {
    _isHistoryLoading = true;
    notifyListeners();
    try {
      _transactions = await _transactionService.fetchAll();
    } finally {
      _isHistoryLoading = false;
      notifyListeners();
    }
  }

  Future<TransactionModel> checkout({
    required PaymentMethod method,
    required int amountPaid,
    required String cashierName,
  }) async {
    if (_cart.isEmpty) {
      throw const CheckoutException('Keranjang masih kosong');
    }
    final paid = method == PaymentMethod.cash ? amountPaid : total;
    if (paid < total) {
      throw const CheckoutException('Uang yang diterima kurang dari total belanja');
    }
    _isProcessing = true;
    notifyListeners();
    try {
      final items = cartItems;
      final cartSubtotal = subtotal;
      final cartTax = tax;
      try {
        await _productProvider.reduceStock({
          for (final item in items) item.product.id: item.qty,
        });
      } on StockException catch (error) {
        throw CheckoutException(error.message);
      }
      final transaction = await _transactionService.create(
        items: items,
        subtotal: cartSubtotal,
        tax: cartTax,
        method: method,
        amountPaid: paid,
        cashierName: cashierName,
      );
      _transactions = [transaction, ..._transactions];
      _cart.clear();
      return transaction;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }
}