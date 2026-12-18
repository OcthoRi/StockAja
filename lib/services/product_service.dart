import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../core/constants/product_icons.dart';
import '../core/network/firebase_error.dart';
import '../models/product_model.dart';

class StockException implements Exception {
  final String message;

  const StockException(this.message);
}

class ProductException implements Exception {
  final String message;

  const ProductException(this.message);
}

class ProductService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _products =>
      _db.collection('products');

  static int _int(Object? value) => (value as num).toInt();

  static String _nameDocId(String name) =>
      base64Url.encode(utf8.encode(ProductModel.nameKey(name))).replaceAll('=', '');

  ProductModel _fromMap(Map<String, dynamic> data) {
    return ProductModel(
      id: _int(data['id']),
      name: data['name'] as String,
      category: data['category'] as String,
      price: _int(data['price']),
      stock: _int(data['stock']),
      minStock: (data['minStock'] as num?)?.toInt() ?? ProductModel.defaultMinStock,
      icon: ProductIcons.fromKey(data['iconKey'] as String?),
      imageAsset: data['imageAsset'] as String?,
    );
  }

  Future<List<ProductModel>> fetchProducts() async {
    final snapshot = await _products.get();
    final list = snapshot.docs.map((doc) => _fromMap(doc.data())).toList()
      ..sort((a, b) => a.id.compareTo(b.id));
    return List<ProductModel>.unmodifiable(list);
  }

  Future<List<ProductModel>> reduceStock(Map<int, int> quantities) async {
    try {
      await _db.runTransaction((transaction) async {
        final snapshots = <int, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final id in quantities.keys) {
          snapshots[id] = await transaction.get(_products.doc('$id'));
        }
        for (final entry in quantities.entries) {
          final data = snapshots[entry.key]!.data();
          if (data == null) {
            throw const StockException('Produk tidak ditemukan');
          }
          final stock = _int(data['stock']);
          if (entry.value > stock) {
            throw StockException(
              'Stok ${data['name']} tidak mencukupi (tersisa $stock)',
            );
          }
        }
        for (final entry in quantities.entries) {
          final stock = _int(snapshots[entry.key]!.data()!['stock']);
          transaction.update(
            _products.doc('${entry.key}'),
            {'stock': stock - entry.value},
          );
        }
      });
    } on FirebaseException catch (error) {
      throw StockException(firebaseMessage(error));
    }
    return fetchProducts();
  }

  Future<List<ProductModel>> increaseStock(Map<int, int> quantities) async {
    try {
      await _db.runTransaction((transaction) async {
        final snapshots = <int, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final id in quantities.keys) {
          snapshots[id] = await transaction.get(_products.doc('$id'));
        }
        for (final entry in quantities.entries) {
          final data = snapshots[entry.key]!.data();
          if (data == null) {
            throw const StockException('Produk tidak ditemukan');
          }
          transaction.update(
            _products.doc('${entry.key}'),
            {'stock': _int(data['stock']) + entry.value},
          );
        }
      });
    } on FirebaseException catch (error) {
      throw StockException(firebaseMessage(error));
    }
    return fetchProducts();
  }

  Future<List<ProductModel>> addProduct({
    required String name,
    required String category,
    required int price,
    required int stock,
    required int minStock,
    required IconData icon,
    String? imageAsset,
  }) async {
    final nameRef = _db.collection('product_names').doc(_nameDocId(name));
    final counterRef = _db.collection('counters').doc('products');
    try {
      await _db.runTransaction((transaction) async {
        final nameSnapshot = await transaction.get(nameRef);
        if (nameSnapshot.exists) {
          throw ProductException('Produk "$name" sudah ada');
        }
        final counterSnapshot = await transaction.get(counterRef);
        final last = (counterSnapshot.data()?['last'] as num?)?.toInt() ?? -1;
        final newId = last + 1;
        transaction.set(counterRef, {'last': newId});
        transaction.set(nameRef, {'productId': newId});
        transaction.set(_products.doc('$newId'), {
          'id': newId,
          'name': name,
          'nameKey': ProductModel.nameKey(name),
          'category': category,
          'price': price,
          'stock': stock,
          'minStock': minStock,
          'iconKey': ProductIcons.keyOf(icon),
          'imageAsset': imageAsset,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (error) {
      throw ProductException(firebaseMessage(error));
    }
    return fetchProducts();
  }
}