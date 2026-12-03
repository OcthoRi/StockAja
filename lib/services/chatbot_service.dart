import '../core/constants/app_constants.dart';
import '../core/constants/role_constants.dart';
import '../core/utils/currency_formatter.dart';
import '../core/utils/date_formatter.dart';
import '../core/utils/stock_status_helper.dart';
import '../models/daily_report_model.dart';
import '../models/product_model.dart';
import '../models/restock_request_model.dart';

enum ChatIntent {
  greeting,
  thanks,
  help,
  productStock,
  productPrice,
  categoryStock,
  lowStock,
  emptyStock,
  restockStatus,
  awaitingReceipt,
  revenueToday,
  revenueWeek,
  topProducts,
  reportValidation,
  unknown,
}

class ChatDataSnapshot {
  final List<ProductModel> products;
  final List<RestockRequestModel> restockRequests;
  final List<DailyReportModel> reports;
  final List<TopProductModel> topProducts;
  final int weeklyRevenue;
  final int averageDailyRevenue;
  final int pendingValidationCount;

  const ChatDataSnapshot({
    required this.products,
    required this.restockRequests,
    required this.reports,
    required this.topProducts,
    required this.weeklyRevenue,
    required this.averageDailyRevenue,
    required this.pendingValidationCount,
  });
}

class ChatbotService {
  static const Set<ChatIntent> _commonIntents = {
    ChatIntent.greeting,
    ChatIntent.thanks,
    ChatIntent.help,
    ChatIntent.unknown,
  };

  static const Map<UserRole, Set<ChatIntent>> _roleIntents = {
    UserRole.kasir: {
      ChatIntent.productStock,
      ChatIntent.productPrice,
      ChatIntent.categoryStock,
      ChatIntent.emptyStock,
    },
    UserRole.gudang: {
      ChatIntent.productStock,
      ChatIntent.categoryStock,
      ChatIntent.lowStock,
      ChatIntent.emptyStock,
      ChatIntent.restockStatus,
      ChatIntent.awaitingReceipt,
    },
    UserRole.manager: {
      ChatIntent.productStock,
      ChatIntent.categoryStock,
      ChatIntent.lowStock,
      ChatIntent.emptyStock,
      ChatIntent.restockStatus,
      ChatIntent.revenueToday,
      ChatIntent.revenueWeek,
      ChatIntent.topProducts,
      ChatIntent.reportValidation,
    },
  };

  static const Map<UserRole, List<String>> _capabilities = {
    UserRole.kasir: [
      'Cek stok produk, contoh: "Stok Indomie Goreng"',
      'Cek harga produk, contoh: "Harga Aqua 600 ml"',
      'Melihat produk yang sedang habis',
    ],
    UserRole.gudang: [
      'Melihat produk yang stoknya menipis atau habis',
      'Status pengajuan restock (Pending, Approved, Rejected)',
      'Barang yang menunggu diterima',
    ],
    UserRole.manager: [
      'Omzet hari ini dan 7 hari terakhir',
      'Produk terlaris',
      'Laporan yang belum divalidasi dan restock yang menunggu keputusan',
    ],
  };

  static const Map<UserRole, List<String>> _quickPrompts = {
    UserRole.kasir: [
      'Stok Indomie Goreng',
      'Harga Aqua 600 ml',
      'Produk yang habis',
      'Stok kategori Minuman',
    ],
    UserRole.gudang: [
      'Stok yang menipis',
      'Produk yang habis',
      'Status restock',
      'Barang menunggu diterima',
    ],
    UserRole.manager: [
      'Omzet hari ini',
      'Omzet 7 hari terakhir',
      'Produk terlaris',
      'Laporan belum divalidasi',
    ],
  };

  static const Set<String> _unitTokens = {'uht', 'gram', 'liter'};

  static const Set<String> _fillerTokens = {
    'stok',
    'stock',
    'sisa',
    'sisanya',
    'stoknya',
    'persediaan',
    'tersedia',
    'ketersediaan',
    'ada',
    'berapa',
    'berapakah',
    'tinggal',
    'jumlah',
    'harga',
    'harganya',
    'price',
    'biaya',
    'cek',
    'lihat',
    'tolong',
    'dong',
    'ya',
    'nya',
    'yang',
    'di',
    'ke',
    'ini',
    'itu',
    'saya',
    'aku',
    'mau',
    'ingin',
    'tahu',
    'tentang',
    'untuk',
    'dan',
    'atau',
    'masih',
    'produk',
    'barang',
    'item',
    'apa',
    'apakah',
    'dari',
    'pada',
    'sekarang',
    'saat',
    'hari',
    'gimana',
    'bagaimana',
    'kategori',
    'jenis',
    'semua',
    'minta',
    'info',
    'informasi',
    'kasih',
    'tampilkan',
    'tunjukkan',
    'rupiah',
    'out',
    'of',
  };

  List<String> quickPrompts(UserRole role) =>
      _quickPrompts[role] ?? const <String>[];

  String greeting(UserRole role, String userName) {
    return 'Halo, $userName! Saya Asisten StockAja untuk peran ${role.label}.\n\n'
        'Saya bisa membantu:\n${_capabilityLines(role)}\n\n'
        'Silakan ketik pertanyaan atau pilih saran di bawah.';
  }

  Future<String> reply({
    required String message,
    required UserRole role,
    required String userName,
    required ChatDataSnapshot data,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));

    final text = _normalize(message);
    if (text.isEmpty) return _unknownReply(role);

    final matched = _matchProducts(text, data.products);
    final category = _findCategory(text);
    final intent = _detectIntent(text, matched, category != null);

    final allowed = _commonIntents.contains(intent) ||
        (_roleIntents[role]?.contains(intent) ?? false);
    if (!allowed) return _restrictedReply(role);

    switch (intent) {
      case ChatIntent.greeting:
        return greeting(role, userName);
      case ChatIntent.thanks:
        return 'Sama-sama! Kabari saya jika ada pertanyaan lain seputar StockAja.';
      case ChatIntent.help:
        return _helpReply(role);
      case ChatIntent.productStock:
        return _stockReply(role, text, matched, data);
      case ChatIntent.productPrice:
        return _priceReply(text, matched, data);
      case ChatIntent.categoryStock:
        return _categoryReply(category!, data);
      case ChatIntent.lowStock:
        return _lowStockReply(role, data);
      case ChatIntent.emptyStock:
        return _emptyStockReply(role, data);
      case ChatIntent.restockStatus:
        return _restockReply(role, text, matched, data);
      case ChatIntent.awaitingReceipt:
        return _awaitingReceiptReply(role, data);
      case ChatIntent.revenueToday:
        return _revenueTodayReply(data);
      case ChatIntent.revenueWeek:
        return _revenueWeekReply(data);
      case ChatIntent.topProducts:
        return _topProductsReply(data);
      case ChatIntent.reportValidation:
        return _reportValidationReply(data);
      case ChatIntent.unknown:
        return _unknownReply(role);
    }
  }

  static String _normalize(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  static bool _has(String text, List<String> phrases) =>
      phrases.any((phrase) => text.contains(phrase));

  static bool _hasWord(String text, List<String> words) {
    final tokens = text.split(' ').toSet();
    return words.any((word) => tokens.contains(word));
  }

  static Set<String> _productTokens(String name) => _normalize(name)
      .split(' ')
      .where(
        (token) =>
            token.length >= 3 &&
            int.tryParse(token) == null &&
            !_unitTokens.contains(token),
      )
      .toSet();

  static List<ProductModel> _matchProducts(
    String text,
    List<ProductModel> products,
  ) {
    final words = text.split(' ').toSet();
    final scored = <MapEntry<ProductModel, int>>[];
    var best = 0;
    for (final product in products) {
      final score =
          _productTokens(product.name).where((token) => words.contains(token)).length;
      if (score == 0) continue;
      scored.add(MapEntry(product, score));
      if (score > best) best = score;
    }
    return scored
        .where((entry) => entry.value == best)
        .map((entry) => entry.key)
        .toList();
  }

  static String? _findCategory(String text) {
    for (final category in AppConstants.productCategories) {
      if (category == AppConstants.allCategories) continue;
      if (text.contains(category.toLowerCase())) return category;
    }
    return null;
  }

  static ChatIntent _detectIntent(
    String text,
    List<ProductModel> matched,
    bool categoryFound,
  ) {
    if (_has(text, [
      'terlaris',
      'paling laku',
      'paling banyak terjual',
      'best seller',
      'bestseller',
      'laris',
    ])) {
      return ChatIntent.topProducts;
    }
    if (_has(text, [
      'omzet',
      'pendapatan',
      'penjualan',
      'pemasukan',
      'revenue',
      'transaksi',
    ])) {
      return _has(text, ['minggu', '7 hari', 'tujuh hari', 'mingguan', 'rata rata'])
          ? ChatIntent.revenueWeek
          : ChatIntent.revenueToday;
    }
    if (_has(text, ['validasi', 'laporan'])) return ChatIntent.reportValidation;
    if (_has(text, [
      'belum diterima',
      'menunggu diterima',
      'barang masuk',
      'penerimaan',
      'belum datang',
      'kiriman',
    ])) {
      return ChatIntent.awaitingReceipt;
    }
    if (_has(text, ['restock', 're stock', 'pengajuan', 'permintaan barang'])) {
      return ChatIntent.restockStatus;
    }
    if (_has(text, [
      'menipis',
      'hampir habis',
      'mau habis',
      'segera habis',
      'stok rendah',
      'stok sedikit',
    ])) {
      return ChatIntent.lowStock;
    }
    if (_has(text, ['habis', 'kosong', 'out of stock', 'stok nol'])) {
      return ChatIntent.emptyStock;
    }
    if (_has(text, ['harga', 'price', 'biaya', 'berapa rupiah'])) {
      return ChatIntent.productPrice;
    }
    if (_has(text, [
      'stok',
      'stock',
      'sisa',
      'persediaan',
      'tersedia',
      'ketersediaan',
      'tinggal berapa',
      'ada berapa',
      'jumlah',
    ])) {
      return matched.isEmpty && categoryFound
          ? ChatIntent.categoryStock
          : ChatIntent.productStock;
    }
    if (matched.isNotEmpty) return ChatIntent.productStock;
    if (_has(text, ['terima kasih', 'terimakasih', 'makasih', 'thanks', 'thank you'])) {
      return ChatIntent.thanks;
    }
    if (_has(text, [
      'bantuan',
      'help',
      'bisa apa',
      'bisa bantu',
      'bisa membantu',
      'fitur',
      'siapa kamu',
      'kamu siapa',
      'apa saja',
    ])) {
      return ChatIntent.help;
    }
    if (_hasWord(text, [
      'halo',
      'hai',
      'hi',
      'hello',
      'pagi',
      'siang',
      'sore',
      'malam',
      'assalamualaikum',
    ])) {
      return ChatIntent.greeting;
    }
    return ChatIntent.unknown;
  }

  static String _capabilityLines(UserRole role) =>
      (_capabilities[role] ?? const <String>[])
          .map((line) => '• $line')
          .join('\n');

  static String _statusLine(ProductModel product) =>
      '${product.stock} unit (${StockStatusHelper.name(product.stock)})';

  static String _sampleProduct(ChatDataSnapshot data) =>
      data.products.isEmpty ? 'Indomie Goreng' : data.products.first.name;

  static const String _notLoadedReply =
      'Data belum selesai dimuat. Coba tanyakan lagi dalam beberapa detik.';

  String _helpReply(UserRole role) {
    return 'Saya Asisten StockAja. Sebagai ${role.label}, Anda bisa bertanya tentang:\n'
        '${_capabilityLines(role)}\n\n'
        'Pertanyaan di luar aplikasi StockAja tidak bisa saya jawab.';
  }

  String _unknownReply(UserRole role) {
    return 'Maaf, saya tidak tahu jawaban untuk pertanyaan itu. Saya hanya melayani '
        'pertanyaan seputar aplikasi StockAja, jadi topik di luar aplikasi '
        '(misalnya membeli makanan di luar atau hal umum lainnya) tidak bisa saya bantu.\n\n'
        'Sebagai ${role.label}, Anda bisa menanyakan:\n${_capabilityLines(role)}';
  }

  String _restrictedReply(UserRole role) {
    return 'Maaf, informasi itu tidak tersedia untuk peran ${role.label}.\n\n'
        'Sebagai ${role.label}, Anda bisa menanyakan:\n${_capabilityLines(role)}';
  }

  String _askOrNotFound(String text, ChatDataSnapshot data) {
    final leftover = text
        .split(' ')
        .where((token) => token.isNotEmpty && !_fillerTokens.contains(token))
        .toList();
    final sample = _sampleProduct(data);
    if (leftover.isEmpty) {
      return 'Produk apa yang ingin Anda cek? Sebutkan nama produknya, misalnya "$sample".';
    }
    return 'Maaf, saya tidak tahu produk tersebut karena tidak ada di katalog StockAja. '
        'Saya hanya melayani informasi seputar StockAja.\n\n'
        'Coba sebut nama produk yang ada, misalnya "$sample".';
  }

  String _stockReply(
    UserRole role,
    String text,
    List<ProductModel> matched,
    ChatDataSnapshot data,
  ) {
    if (data.products.isEmpty) return _notLoadedReply;
    if (matched.isEmpty) return _askOrNotFound(text, data);

    final shown = matched.take(4).toList();
    final buffer = StringBuffer();

    if (shown.length > 1) {
      buffer.writeln('Ditemukan ${shown.length} produk yang cocok:');
      for (final product in shown) {
        final price = role == UserRole.kasir ? ', ${rupiah(product.price)}' : '';
        buffer.writeln('• ${product.name}: ${_statusLine(product)}$price');
      }
      return buffer.toString().trim();
    }

    final product = shown.first;
    buffer.writeln(product.name);
    buffer.writeln('• Stok: ${_statusLine(product)}');
    if (role == UserRole.kasir) {
      buffer.writeln('• Harga: ${rupiah(product.price)}');
      if (product.stock <= 0) {
        buffer.writeln('\nProduk ini tidak bisa dijual sampai stok bertambah.');
      }
    } else {
      for (final request in data.restockRequests) {
        if (request.productId != product.id) continue;
        if (request.status == RestockStatus.pending) {
          buffer.writeln(
            '\nAda pengajuan restock Pending sebanyak ${request.qty} unit.',
          );
          break;
        }
        if (request.awaitingReceipt) {
          buffer.writeln(
            '\nRestock ${request.qty} unit sudah disetujui dan menunggu penerimaan.',
          );
          break;
        }
      }
    }
    return buffer.toString().trim();
  }

  String _priceReply(
    String text,
    List<ProductModel> matched,
    ChatDataSnapshot data,
  ) {
    if (data.products.isEmpty) return _notLoadedReply;
    if (matched.isEmpty) return _askOrNotFound(text, data);

    final shown = matched.take(4).toList();
    if (shown.length == 1) {
      final product = shown.first;
      return 'Harga ${product.name}: ${rupiah(product.price)} per unit.\n'
          'Stok saat ini: ${_statusLine(product)}.';
    }
    final buffer = StringBuffer('Ditemukan ${shown.length} produk yang cocok:\n');
    for (final product in shown) {
      buffer.writeln('• ${product.name}: ${rupiah(product.price)}');
    }
    return buffer.toString().trim();
  }

  String _categoryReply(String category, ChatDataSnapshot data) {
    if (data.products.isEmpty) return _notLoadedReply;
    final items =
        data.products.where((product) => product.category == category).toList();
    if (items.isEmpty) return 'Belum ada produk pada kategori $category.';
    final buffer = StringBuffer('Stok kategori $category:\n');
    for (final product in items) {
      buffer.writeln('• ${product.name}: ${_statusLine(product)}');
    }
    return buffer.toString().trim();
  }

  String _lowStockReply(UserRole role, ChatDataSnapshot data) {
    if (data.products.isEmpty) return _notLoadedReply;
    final items = data.products
        .where((product) => StockStatusHelper.of(product.stock) == StockStatus.low)
        .toList()
      ..sort((a, b) => a.stock.compareTo(b.stock));
    if (items.isEmpty) {
      return 'Tidak ada produk yang menipis saat ini. Semua stok dalam kondisi aman.';
    }
    final buffer = StringBuffer(
      '${items.length} produk stoknya menipis (${StockStatusHelper.lowThreshold} unit atau kurang):\n',
    );
    for (final product in items) {
      buffer.writeln('• ${product.name}: ${product.stock} unit');
    }
    if (role == UserRole.gudang) {
      buffer.writeln('\nAnda bisa mengajukan restock lewat tab Restock.');
    }
    return buffer.toString().trim();
  }

  String _emptyStockReply(UserRole role, ChatDataSnapshot data) {
    if (data.products.isEmpty) return _notLoadedReply;
    final items = data.products.where((product) => product.stock <= 0).toList();
    if (items.isEmpty) return 'Tidak ada produk yang habis. Semua produk tersedia.';
    final buffer = StringBuffer('${items.length} produk sedang habis:\n');
    for (final product in items) {
      buffer.writeln('• ${product.name}');
    }
    if (role == UserRole.kasir) {
      buffer.writeln('\nProduk di atas tidak bisa ditambahkan ke keranjang.');
    } else if (role == UserRole.gudang) {
      buffer.writeln('\nPertimbangkan untuk mengajukan restock.');
    }
    return buffer.toString().trim();
  }

  static String _requestLine(RestockRequestModel request) {
    final reason = request.status == RestockStatus.rejected &&
            request.reviewNote != null &&
            request.reviewNote!.isNotEmpty
        ? ' (alasan: ${request.reviewNote})'
        : '';
    return '• ${request.productName}: ${request.qty} unit, ${request.status.label}, '
        '${DateFormatter.date(request.requestedAt)}$reason';
  }

  String _restockReply(
    UserRole role,
    String text,
    List<ProductModel> matched,
    ChatDataSnapshot data,
  ) {
    final requests = data.restockRequests;
    if (requests.isEmpty) return 'Belum ada pengajuan restock.';

    RestockStatus? status;
    if (_has(text, ['rejected', 'ditolak', 'tolak'])) {
      status = RestockStatus.rejected;
    } else if (_has(text, ['approved', 'disetujui'])) {
      status = RestockStatus.approved;
    } else if (_has(text, [
      'pending',
      'menunggu persetujuan',
      'belum disetujui',
      'belum diproses',
    ])) {
      status = RestockStatus.pending;
    }

    final productIds = matched.map((product) => product.id).toSet();

    if (status == null && matched.isEmpty) {
      int countOf(RestockStatus value) =>
          requests.where((request) => request.status == value).length;
      final pending = requests
          .where((request) => request.status == RestockStatus.pending)
          .toList();
      final buffer = StringBuffer('Ringkasan pengajuan restock:\n');
      buffer.writeln('• Pending: ${countOf(RestockStatus.pending)}');
      buffer.writeln('• Approved: ${countOf(RestockStatus.approved)}');
      buffer.writeln('• Rejected: ${countOf(RestockStatus.rejected)}');
      if (pending.isNotEmpty) {
        buffer.writeln('\nMenunggu persetujuan:');
        for (final request in pending.take(3)) {
          buffer.writeln(_requestLine(request));
        }
        if (role == UserRole.manager) {
          buffer.writeln('\nBuka tab Restock untuk menyetujui atau menolak.');
        }
      }
      return buffer.toString().trim();
    }

    final filtered = requests.where((request) {
      final matchStatus = status == null || request.status == status;
      final matchProduct =
          productIds.isEmpty || productIds.contains(request.productId);
      return matchStatus && matchProduct;
    }).toList();

    final label = status == null ? '' : ' berstatus ${status.label}';
    final subject = matched.isEmpty ? '' : ' untuk ${matched.first.name}';
    if (filtered.isEmpty) return 'Tidak ada pengajuan restock$label$subject.';

    final buffer = StringBuffer(
      'Pengajuan restock$label$subject (${filtered.length}):\n',
    );
    for (final request in filtered.take(5)) {
      buffer.writeln(_requestLine(request));
    }
    return buffer.toString().trim();
  }

  String _awaitingReceiptReply(UserRole role, ChatDataSnapshot data) {
    final waiting =
        data.restockRequests.where((request) => request.awaitingReceipt).toList();
    if (waiting.isEmpty) return 'Tidak ada barang yang menunggu penerimaan.';
    final buffer = StringBuffer('${waiting.length} restock menunggu diterima:\n');
    for (final request in waiting) {
      final date = request.reviewedAt == null
          ? ''
          : ', disetujui ${DateFormatter.date(request.reviewedAt!)}';
      buffer.writeln('• ${request.productName}: ${request.qty} unit$date');
    }
    if (role == UserRole.gudang) {
      buffer.writeln('\nCatat penerimaannya di tab Barang Masuk.');
    }
    return buffer.toString().trim();
  }

  String _revenueTodayReply(ChatDataSnapshot data) {
    DailyReportModel? today;
    for (final report in data.reports) {
      if (DateFormatter.isToday(report.date)) {
        today = report;
        break;
      }
    }
    if (today == null) return 'Data pendapatan hari ini belum tersedia.';
    final buffer = StringBuffer(
      'Omzet hari ini: ${rupiah(today.revenue)} dari ${today.transactionCount} transaksi.\n',
    );
    buffer.writeln('• Tunai: ${rupiah(today.cashAmount)}');
    buffer.writeln('• QRIS: ${rupiah(today.qrisAmount)}');
    buffer.writeln('• Debit: ${rupiah(today.debitAmount)}');
    buffer.writeln(
      '\nLaporan hari ini ${today.isValidated ? 'sudah' : 'belum'} divalidasi.',
    );
    return buffer.toString().trim();
  }

  String _revenueWeekReply(ChatDataSnapshot data) {
    final week = data.reports.take(7).toList();
    if (week.isEmpty) return 'Data pendapatan belum tersedia.';
    var best = week.first;
    for (final report in week) {
      if (report.revenue > best.revenue) best = report;
    }
    final buffer = StringBuffer(
      'Omzet ${week.length} hari terakhir: ${rupiah(data.weeklyRevenue)}\n',
    );
    buffer.writeln('• Rata-rata harian: ${rupiah(data.averageDailyRevenue)}');
    buffer.writeln(
      '• Hari tertinggi: ${DateFormatter.weekdayLong(best.date)}, '
      '${DateFormatter.date(best.date)} (${rupiah(best.revenue)})',
    );
    return buffer.toString().trim();
  }

  String _topProductsReply(ChatDataSnapshot data) {
    if (data.topProducts.isEmpty) return 'Data produk terlaris belum tersedia.';
    final buffer = StringBuffer('Produk terlaris:\n');
    for (var i = 0; i < data.topProducts.length; i++) {
      final product = data.topProducts[i];
      buffer.writeln('${i + 1}. ${product.name}: ${product.qty} unit terjual');
    }
    return buffer.toString().trim();
  }

  String _reportValidationReply(ChatDataSnapshot data) {
    if (data.reports.isEmpty) return 'Data laporan belum tersedia.';
    final pending = data.reports.where((report) => !report.isValidated).toList();
    if (pending.isEmpty) return 'Semua laporan harian sudah divalidasi.';
    final buffer = StringBuffer('${pending.length} laporan belum divalidasi:\n');
    for (final report in pending.take(5)) {
      buffer.writeln(
        '• ${DateFormatter.weekdayLong(report.date)}, ${DateFormatter.date(report.date)}: ${rupiah(report.revenue)}',
      );
    }
    buffer.writeln('\nBuka tab Laporan untuk memvalidasinya.');
    return buffer.toString().trim();
  }
}