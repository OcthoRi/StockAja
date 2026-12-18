import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/network/firebase_error.dart';
import '../core/utils/date_formatter.dart';
import '../models/cart_item_model.dart';
import '../models/transaction_model.dart';

class CheckoutException implements Exception {
  final String message;

  const CheckoutException(this.message);
}

class TransactionService {
  static const String _idChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Random _random = Random();

  CollectionReference<Map<String, dynamic>> get _transactions =>
      _db.collection('transactions');

  static int _int(Object? value) => (value as num).toInt();

  String _newId(DateTime time) {
    final suffix = List.generate(
      4,
      (_) => _idChars[_random.nextInt(_idChars.length)],
    ).join();
    return 'TRX-${DateFormatter.compactStamp(time)}-$suffix';
  }

  TransactionModel _fromMap(Map<String, dynamic> data) {
    final rawItems = data['items'] as List<dynamic>? ?? const [];
    final items = rawItems.map((raw) {
      final item = raw as Map<String, dynamic>;
      return TransactionItemModel(
        productId: _int(item['productId']),
        name: item['name'] as String,
        price: _int(item['price']),
        qty: _int(item['qty']),
      );
    }).toList();
    return TransactionModel(
      id: data['id'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      cashierName: data['cashierName'] as String? ?? '-',
      items: items,
      subtotal: _int(data['subtotal']),
      tax: _int(data['tax']),
      total: _int(data['total']),
      paymentMethod: PaymentMethod.values.firstWhere(
        (method) => method.name == data['paymentMethod'],
        orElse: () => PaymentMethod.cash,
      ),
      amountPaid: _int(data['amountPaid']),
    );
  }

  Future<List<TransactionModel>> fetchAll() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const [];
    final snapshot = await _transactions.where('cashierId', isEqualTo: uid).get();
    final list = snapshot.docs.map((doc) => _fromMap(doc.data())).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<TransactionModel>.unmodifiable(list);
  }

  Future<List<TransactionModel>> fetchSince(DateTime since) async {
    final snapshot = await _transactions
        .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(since))
        .get();
    final list = snapshot.docs.map((doc) => _fromMap(doc.data())).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<TransactionModel>.unmodifiable(list);
  }

  Future<TransactionModel> create({
    required List<CartItemModel> items,
    required int subtotal,
    required int tax,
    required PaymentMethod method,
    required int amountPaid,
    required String cashierName,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const CheckoutException('Sesi berakhir. Silakan masuk kembali');
    }
    final now = DateTime.now();
    final id = _newId(now);
    final lines = items
        .map(
          (item) => {
            'productId': item.product.id,
            'name': item.product.name,
            'price': item.product.price,
            'qty': item.qty,
          },
        )
        .toList();
    final total = subtotal + tax;
    try {
      await _transactions.doc(id).set({
        'id': id,
        'createdAt': Timestamp.fromDate(now),
        'cashierId': user.uid,
        'cashierName': cashierName,
        'items': lines,
        'subtotal': subtotal,
        'tax': tax,
        'total': total,
        'paymentMethod': method.name,
        'amountPaid': amountPaid,
      });
    } on FirebaseException catch (error) {
      throw CheckoutException(
        'Transaksi gagal disimpan. ${firebaseMessage(error)}',
      );
    }
    return TransactionModel(
      id: id,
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
      total: total,
      paymentMethod: method,
      amountPaid: amountPaid,
    );
  }
}