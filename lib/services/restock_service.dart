import '../core/utils/date_formatter.dart';
import '../models/incoming_goods_model.dart';
import '../models/product_model.dart';
import '../models/restock_request_model.dart';

class RestockException implements Exception {
  final String message;

  const RestockException(this.message);
}

class RestockService {
  final List<RestockRequestModel> _requests = [];
  final List<IncomingGoodsModel> _incoming = [];
  int _requestCounter = 4;
  int _incomingCounter = 1;

  RestockService() {
    final now = DateTime.now();

    final receivedTime = now.subtract(const Duration(days: 3));
    final receivedRequest = RestockRequestModel(
      id: _requestId(receivedTime, 1),
      productId: 6,
      productName: ProductModel.dummy[6].name,
      qty: 30,
      note: 'Stok susu menipis menjelang akhir bulan',
      status: RestockStatus.approved,
      requestedBy: 'Siti Rahma',
      requestedAt: receivedTime,
      reviewedBy: 'Andi Pratama',
      reviewedAt: receivedTime.add(const Duration(hours: 3)),
      isReceived: true,
    );

    final rejectedTime = now.subtract(const Duration(days: 1));
    final rejectedRequest = RestockRequestModel(
      id: _requestId(rejectedTime, 2),
      productId: 10,
      productName: ProductModel.dummy[10].name,
      qty: 60,
      note: 'Persediaan teh botol hampir habis',
      status: RestockStatus.rejected,
      requestedBy: 'Siti Rahma',
      requestedAt: rejectedTime,
      reviewedBy: 'Andi Pratama',
      reviewedAt: rejectedTime.add(const Duration(hours: 2)),
      reviewNote: 'Stok gudang induk masih cukup, tunda hingga akhir pekan',
    );

    final approvedTime = now.subtract(const Duration(hours: 5));
    final approvedRequest = RestockRequestModel(
      id: _requestId(approvedTime, 3),
      productId: 7,
      productName: ProductModel.dummy[7].name,
      qty: 40,
      note: 'Stok telur kosong, banyak permintaan pelanggan',
      status: RestockStatus.approved,
      requestedBy: 'Siti Rahma',
      requestedAt: approvedTime,
      reviewedBy: 'Andi Pratama',
      reviewedAt: now.subtract(const Duration(hours: 3)),
    );

    final pendingTime = now.subtract(const Duration(hours: 2));
    final pendingRequest = RestockRequestModel(
      id: _requestId(pendingTime, 4),
      productId: 3,
      productName: ProductModel.dummy[3].name,
      qty: 60,
      note: 'Stok minyak goreng di bawah batas minimum',
      status: RestockStatus.pending,
      requestedBy: 'Siti Rahma',
      requestedAt: pendingTime,
    );

    _requests.addAll([
      pendingRequest,
      approvedRequest,
      rejectedRequest,
      receivedRequest,
    ]);

    _incoming.add(
      IncomingGoodsModel(
        id: _incomingId(receivedTime.add(const Duration(days: 1)), 1),
        productId: 6,
        productName: ProductModel.dummy[6].name,
        qty: 30,
        supplier: 'PT Sumber Susu Nusantara',
        note: 'Kondisi barang baik',
        receivedBy: 'Siti Rahma',
        receivedAt: receivedTime.add(const Duration(days: 1)),
        restockId: receivedRequest.id,
      ),
    );
  }

  static String _requestId(DateTime time, int number) =>
      'RST-${DateFormatter.compactStamp(time)}-${number.toString().padLeft(3, '0')}';

  static String _incomingId(DateTime time, int number) =>
      'IN-${DateFormatter.compactStamp(time)}-${number.toString().padLeft(3, '0')}';

  Future<List<RestockRequestModel>> fetchRequests() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return List<RestockRequestModel>.unmodifiable(_requests);
  }

  Future<List<IncomingGoodsModel>> fetchIncoming() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return List<IncomingGoodsModel>.unmodifiable(_incoming);
  }

  Future<RestockRequestModel> createRequest({
    required int productId,
    required String productName,
    required int qty,
    required String note,
    required String requestedBy,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    _requestCounter++;
    final now = DateTime.now();
    final request = RestockRequestModel(
      id: _requestId(now, _requestCounter),
      productId: productId,
      productName: productName,
      qty: qty,
      note: note,
      status: RestockStatus.pending,
      requestedBy: requestedBy,
      requestedAt: now,
    );
    _requests.insert(0, request);
    return request;
  }

  Future<RestockRequestModel> review({
    required String id,
    required bool approved,
    required String reviewer,
    String? reviewNote,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    final index = _requests.indexWhere((request) => request.id == id);
    if (index == -1) {
      throw const RestockException('Pengajuan tidak ditemukan');
    }
    final current = _requests[index];
    if (current.status != RestockStatus.pending) {
      throw const RestockException('Pengajuan sudah diproses sebelumnya');
    }
    final updated = current.copyWith(
      status: approved ? RestockStatus.approved : RestockStatus.rejected,
      reviewedBy: reviewer,
      reviewedAt: DateTime.now(),
      reviewNote: reviewNote,
    );
    _requests[index] = updated;
    return updated;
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
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (restockId != null) {
      final index = _requests.indexWhere((request) => request.id == restockId);
      if (index == -1) {
        throw const RestockException('Pengajuan restock tidak ditemukan');
      }
      if (!_requests[index].awaitingReceipt) {
        throw const RestockException('Pengajuan ini tidak menunggu penerimaan');
      }
      _requests[index] = _requests[index].copyWith(isReceived: true);
    }
    _incomingCounter++;
    final now = DateTime.now();
    final record = IncomingGoodsModel(
      id: _incomingId(now, _incomingCounter),
      productId: productId,
      productName: productName,
      qty: qty,
      supplier: supplier,
      note: note,
      receivedBy: receivedBy,
      receivedAt: now,
      restockId: restockId,
    );
    _incoming.insert(0, record);
    return record;
  }
}