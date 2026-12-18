import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/network/firebase_error.dart';
import '../core/utils/date_formatter.dart';
import '../models/incoming_goods_model.dart';
import '../models/restock_request_model.dart';

class RestockException implements Exception {
  final String message;

  const RestockException(this.message);
}

class RestockService {
  static const String _idChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Random _random = Random();

  CollectionReference<Map<String, dynamic>> get _requests =>
      _db.collection('restock_requests');

  CollectionReference<Map<String, dynamic>> get _incoming =>
      _db.collection('incoming_goods');

  static int _int(Object? value) => (value as num).toInt();

  static DateTime? _date(Object? value) =>
      value is Timestamp ? value.toDate() : null;

  String _newId(String prefix, DateTime time) {
    final suffix = List.generate(
      4,
      (_) => _idChars[_random.nextInt(_idChars.length)],
    ).join();
    return '$prefix-${DateFormatter.compactStamp(time)}-$suffix';
  }

  RestockRequestModel _requestFromMap(Map<String, dynamic> data) {
    return RestockRequestModel(
      id: data['id'] as String,
      productId: _int(data['productId']),
      productName: data['productName'] as String,
      qty: _int(data['qty']),
      note: data['note'] as String? ?? '',
      status: RestockStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => RestockStatus.pending,
      ),
      requestedBy: data['requestedBy'] as String? ?? '-',
      requestedAt: _date(data['requestedAt']) ?? DateTime.now(),
      reviewedBy: data['reviewedBy'] as String?,
      reviewedAt: _date(data['reviewedAt']),
      reviewNote: data['reviewNote'] as String?,
      isReceived: data['isReceived'] as bool? ?? false,
    );
  }

  IncomingGoodsModel _incomingFromMap(Map<String, dynamic> data) {
    return IncomingGoodsModel(
      id: data['id'] as String,
      productId: _int(data['productId']),
      productName: data['productName'] as String,
      qty: _int(data['qty']),
      supplier: data['supplier'] as String? ?? '-',
      note: data['note'] as String? ?? '',
      receivedBy: data['receivedBy'] as String? ?? '-',
      receivedAt: _date(data['receivedAt']) ?? DateTime.now(),
      restockId: data['restockId'] as String?,
    );
  }

  Future<List<RestockRequestModel>> fetchRequests() async {
    final snapshot = await _requests.get();
    final list = snapshot.docs.map((doc) => _requestFromMap(doc.data())).toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return List<RestockRequestModel>.unmodifiable(list);
  }

  Future<List<IncomingGoodsModel>> fetchIncoming() async {
    final snapshot = await _incoming.get();
    final list = snapshot.docs.map((doc) => _incomingFromMap(doc.data())).toList()
      ..sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return List<IncomingGoodsModel>.unmodifiable(list);
  }

  Future<RestockRequestModel> createRequest({
    required int productId,
    required String productName,
    required int qty,
    required String note,
    required String requestedBy,
  }) async {
    final now = DateTime.now();
    final id = _newId('RST', now);
    try {
      await _requests.doc(id).set({
        'id': id,
        'productId': productId,
        'productName': productName,
        'qty': qty,
        'note': note,
        'status': RestockStatus.pending.name,
        'requestedBy': requestedBy,
        'requestedAt': Timestamp.fromDate(now),
        'reviewedBy': null,
        'reviewedAt': null,
        'reviewNote': null,
        'isReceived': false,
      });
    } on FirebaseException catch (error) {
      throw RestockException(firebaseMessage(error));
    }
    return RestockRequestModel(
      id: id,
      productId: productId,
      productName: productName,
      qty: qty,
      note: note,
      status: RestockStatus.pending,
      requestedBy: requestedBy,
      requestedAt: now,
    );
  }

  Future<RestockRequestModel> review({
    required String id,
    required bool approved,
    required String reviewer,
    String? reviewNote,
  }) async {
    final ref = _requests.doc(id);
    try {
      return await _db.runTransaction<RestockRequestModel>((transaction) async {
        final snapshot = await transaction.get(ref);
        final data = snapshot.data();
        if (data == null) {
          throw const RestockException('Pengajuan tidak ditemukan');
        }
        final current = _requestFromMap(data);
        if (current.status != RestockStatus.pending) {
          throw const RestockException('Pengajuan sudah diproses sebelumnya');
        }
        final now = DateTime.now();
        final status = approved ? RestockStatus.approved : RestockStatus.rejected;
        transaction.update(ref, {
          'status': status.name,
          'reviewedBy': reviewer,
          'reviewedAt': Timestamp.fromDate(now),
          'reviewNote': reviewNote,
        });
        return current.copyWith(
          status: status,
          reviewedBy: reviewer,
          reviewedAt: now,
          reviewNote: reviewNote,
        );
      });
    } on FirebaseException catch (error) {
      throw RestockException(firebaseMessage(error));
    }
  }

  Future<IncomingGoodsModel> recordIncoming({
    required int productId,
    required String productName,
    required int qty,
    required String supplier,
    required String note,
    required String receivedBy,
    String? restockId,
  }) async {
    final now = DateTime.now();
    final id = _newId('IN', now);
    final record = IncomingGoodsModel(
      id: id,
      productId: productId,
      productName: productName,
      qty: qty,
      supplier: supplier,
      note: note,
      receivedBy: receivedBy,
      receivedAt: now,
      restockId: restockId,
    );
    try {
      await _db.runTransaction((transaction) async {
        if (restockId != null) {
          final requestRef = _requests.doc(restockId);
          final snapshot = await transaction.get(requestRef);
          final data = snapshot.data();
          if (data == null) {
            throw const RestockException('Pengajuan restock tidak ditemukan');
          }
          if (!_requestFromMap(data).awaitingReceipt) {
            throw const RestockException('Pengajuan ini tidak menunggu penerimaan');
          }
          transaction.update(requestRef, {'isReceived': true});
        }
        transaction.set(_incoming.doc(id), {
          'id': id,
          'productId': productId,
          'productName': productName,
          'qty': qty,
          'supplier': supplier,
          'note': note,
          'receivedBy': receivedBy,
          'receivedAt': Timestamp.fromDate(now),
          'restockId': restockId,
        });
      });
    } on FirebaseException catch (error) {
      throw RestockException(firebaseMessage(error));
    }
    return record;
  }
}