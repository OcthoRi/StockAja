class IncomingGoodsModel {
  final String id;
  final int productId;
  final String productName;
  final int qty;
  final String supplier;
  final String note;
  final String receivedBy;
  final DateTime receivedAt;
  final String? restockId;

  const IncomingGoodsModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.qty,
    required this.supplier,
    required this.receivedBy,
    required this.receivedAt,
    this.note = '',
    this.restockId,
  });

  bool get addedStock => restockId == null;
}