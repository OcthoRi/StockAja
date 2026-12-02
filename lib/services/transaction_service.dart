import '../core/constants/app_constants.dart';
import '../core/utils/date_formatter.dart';
import '../models/cart_item_model.dart';
import '../models/product_model.dart';
import '../models/transaction_model.dart';

class CheckoutException implements Exception {
  final String message;

  const CheckoutException(this.message);
}

class TransactionService {
  final List<TransactionModel> _transactions = _buildSeed();
  int _counter = 3;

  static String _buildId(DateTime time, int number) =>
      'TRX-${DateFormatter.compactStamp(time)}-${number.toString().padLeft(3, '0')}';

  static List<TransactionModel> _buildSeed() {
    final now = DateTime.now();
    return [
      _seedTransaction(
        3,
        now.subtract(const Duration(minutes: 35)),
        PaymentMethod.qris,
        {0: 5, 5: 2},
      ),
      _seedTransaction(
        2,
        now.subtract(const Duration(hours: 1, minutes: 20)),
        PaymentMethod.cash,
        {2: 1, 3: 1},
      ),
      _seedTransaction(
        1,
        now.subtract(const Duration(hours: 2, minutes: 5)),
        PaymentMethod.debit,
        {8: 2, 9: 1},
      ),
    ];
  }

  static TransactionModel _seedTransaction(
    int number,
    DateTime time,
    PaymentMethod method,
    Map<int, int> lines,
  ) {
    final items = lines.entries.map((entry) {
      final product = ProductModel.dummy[entry.key];
      return TransactionItemModel(
        productId: product.id,
        name: product.name,
        price: product.price,
        qty: entry.value,
      );
    }).toList();
    final subtotal = items.fold<int>(0, (sum, item) => sum + item.subtotal);
    final tax = (subtotal * AppConstants.taxRate).round();
    final total = subtotal + tax;
    final paid =
        method == PaymentMethod.cash ? (total / 5000).ceil() * 5000 : total;
    return TransactionModel(
      id: _buildId(time, number),
      createdAt: time,
      cashierName: 'Budi Santoso',
      items: items,
      subtotal: subtotal,
      tax: tax,
      total: total,
      paymentMethod: method,
      amountPaid: paid,
    );
  }

  Future<List<TransactionModel>> fetchAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<TransactionModel>.unmodifiable(_transactions);
  }

  Future<TransactionModel> create({
    required List<CartItemModel> items,
    required int subtotal,
    required int tax,
    required PaymentMethod method,
    required int amountPaid,
    required String cashierName,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _counter++;
    final now = DateTime.now();
    final transaction = TransactionModel(
      id: _buildId(now, _counter),
      createdAt: now,
      cashierName: cashierName,
      items: items
          .map(
            (item) => TransactionItemModel(
              productId: item.product.id,
              name: item.product.name,
              price: item.product.price,
              qty: item.qty,
            ),
          )
          .toList(),
      subtotal: subtotal,
      tax: tax,
      total: subtotal + tax,
      paymentMethod: method,
      amountPaid: amountPaid,
    );
    _transactions.insert(0, transaction);
    return transaction;
  }
}