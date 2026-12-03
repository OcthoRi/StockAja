import 'package:flutter/foundation.dart';

import '../models/incoming_goods_model.dart';
import '../models/restock_request_model.dart';
import '../services/restock_service.dart';
import 'product_provider.dart';

class RestockProvider extends ChangeNotifier {
  final RestockService _restockService;
  final ProductProvider _productProvider;

  List<RestockRequestModel> _requests = const [];
  List<IncomingGoodsModel> _incoming = const [];
  bool _isLoading = false;
  bool _isSubmitting = false;

  RestockProvider({
    required RestockService restockService,
    required ProductProvider productProvider,
  })  : _restockService = restockService,
        _productProvider = productProvider;

  List<RestockRequestModel> get requests => _requests;
  List<IncomingGoodsModel> get incomingGoods => _incoming;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;

  int get pendingCount =>
      _requests.where((request) => request.status == RestockStatus.pending).length;

  List<RestockRequestModel> get awaitingReceipt =>
      _requests.where((request) => request.awaitingReceipt).toList();

  int countByStatus(RestockStatus status) =>
      _requests.where((request) => request.status == status).length;

  List<RestockRequestModel> byStatus(RestockStatus? status) {
    if (status == null) return _requests;
    return _requests.where((request) => request.status == status).toList();
  }

  bool hasPendingFor(int productId) => _requests.any(
        (request) =>
            request.productId == productId &&
            request.status == RestockStatus.pending,
      );

  List<RestockRequestModel> _sortedRequests(List<RestockRequestModel> source) {
    final sorted = List<RestockRequestModel>.of(source);
    sorted.sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return sorted;
  }

  List<IncomingGoodsModel> _sortedIncoming(List<IncomingGoodsModel> source) {
    final sorted = List<IncomingGoodsModel>.of(source);
    sorted.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return sorted;
  }

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();
    try {
      final requests = await _restockService.fetchRequests();
      final incoming = await _restockService.fetchIncoming();
      _requests = _sortedRequests(requests);
      _incoming = _sortedIncoming(incoming);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<RestockRequestModel> submitRequest({
    required int productId,
    required int qty,
    required String note,
    required String requestedBy,
  }) async {
    final product = _productProvider.findById(productId);
    if (product == null) {
      throw const RestockException('Produk tidak ditemukan');
    }
    _isSubmitting = true;
    notifyListeners();
    try {
      final created = await _restockService.createRequest(
        productId: productId,
        productName: product.name,
        qty: qty,
        note: note,
        requestedBy: requestedBy,
      );
      _requests = _sortedRequests([created, ..._requests]);
      return created;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> approve(String id, String reviewer) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      final updated = await _restockService.review(
        id: id,
        approved: true,
        reviewer: reviewer,
      );
      await _productProvider.increaseStock({updated.productId: updated.qty});
      _requests = _sortedRequests(await _restockService.fetchRequests());
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<void> reject(String id, String reviewer, String reviewNote) async {
    _isSubmitting = true;
    notifyListeners();
    try {
      await _restockService.review(
        id: id,
        approved: false,
        reviewer: reviewer,
        reviewNote: reviewNote,
      );
      _requests = _sortedRequests(await _restockService.fetchRequests());
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  Future<IncomingGoodsModel> recordIncoming({
    required int productId,
    required int qty,
    required String supplier,
    required String note,
    required String receivedBy,
    String? restockId,
  }) async {
    final product = _productProvider.findById(productId);
    if (product == null) {
      throw const RestockException('Produk tidak ditemukan');
    }
    _isSubmitting = true;
    notifyListeners();
    try {
      final record = await _restockService.recordIncoming(
        productId: productId,
        productName: product.name,
        qty: qty,
        supplier: supplier,
        note: note,
        receivedBy: receivedBy,
        restockId: restockId,
      );
      if (restockId == null) {
        await _productProvider.increaseStock({productId: qty});
      }
      _requests = _sortedRequests(await _restockService.fetchRequests());
      _incoming = _sortedIncoming(await _restockService.fetchIncoming());
      return record;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }
}