import 'package:flutter/material.dart';

enum PaymentMethod { cash, qris, debit }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
        PaymentMethod.cash => 'Tunai',
        PaymentMethod.qris => 'QRIS',
        PaymentMethod.debit => 'Debit',
      };

  IconData get icon => switch (this) {
        PaymentMethod.cash => Icons.payments_outlined,
        PaymentMethod.qris => Icons.qr_code_2,
        PaymentMethod.debit => Icons.credit_card,
      };
}

class TransactionItemModel {
  final int productId;
  final String name;
  final int price;
  final int qty;

  const TransactionItemModel({
    required this.productId,
    required this.name,
    required this.price,
    required this.qty,
  });

  int get subtotal => price * qty;
}

class TransactionModel {
  final String id;
  final DateTime createdAt;
  final String cashierName;
  final List<TransactionItemModel> items;
  final int subtotal;
  final int tax;
  final int total;
  final PaymentMethod paymentMethod;
  final int amountPaid;

  const TransactionModel({
    required this.id,
    required this.createdAt,
    required this.cashierName,
    required this.items,
    required this.subtotal,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.amountPaid,
  });

  int get change => amountPaid - total;

  int get itemCount => items.fold(0, (sum, item) => sum + item.qty);
}