import 'package:flutter/material.dart';

void main() => runApp(const StockAjaApp());

class StockAjaApp extends StatelessWidget {
  const StockAjaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'StockAja',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0B6E4F)),
        scaffoldBackgroundColor: const Color(0xFFF4F7F5),
      ),
      home: const KasirPage(),
    );
  }
}

class Product {
  final String name;
  final String category;
  final int price;
  final int stock;
  final IconData icon;

  const Product(this.name, this.category, this.price, this.stock, this.icon);
}

const List<Product> products = [
  Product('Indomie Goreng', 'Makanan', 3500, 120, Icons.ramen_dining),
  Product('Aqua 600 ml', 'Minuman', 4000, 85, Icons.water_drop),
  Product('Beras Premium 5 kg', 'Sembako', 68000, 24, Icons.rice_bowl),
  Product('Minyak Goreng 1 L', 'Sembako', 17500, 6, Icons.opacity),
  Product('Gula Pasir 1 kg', 'Sembako', 16000, 40, Icons.grain),
  Product('Kopi Kapal Api', 'Minuman', 4500, 60, Icons.coffee),
  Product('Susu UHT 1 L', 'Minuman', 18500, 18, Icons.local_drink),
  Product('Telur Ayam 1 kg', 'Sembako', 29000, 0, Icons.egg_alt),
  Product('Sabun Mandi', 'Rumah Tangga', 5500, 32, Icons.soap),
  Product('Deterjen 800 g', 'Rumah Tangga', 21000, 14, Icons.local_laundry_service),
  Product('Teh Botol 450 ml', 'Minuman', 5000, 9, Icons.emoji_food_beverage),
  Product('Roti Tawar', 'Makanan', 16500, 11, Icons.bakery_dining),
];

const List<String> categories = [
  'Semua',
  'Makanan',
  'Minuman',
  'Sembako',
  'Rumah Tangga',
];

String rupiah(int value) {
  final text = value.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => '.',
      );
  return 'Rp $text';
}

class KasirPage extends StatefulWidget {
  const KasirPage({super.key});

  @override
  State<KasirPage> createState() => _KasirPageState();
}

class _KasirPageState extends State<KasirPage> {
  final Map<int, int> cart = {0: 2, 1: 3, 6: 1};
  String selectedCategory = 'Semua';
  String query = '';

  List<int> get visibleIndexes {
    final result = <int>[];
    for (var i = 0; i < products.length; i++) {
      final item = products[i];
      final matchCategory =
          selectedCategory == 'Semua' || item.category == selectedCategory;
      final matchQuery =
          item.name.toLowerCase().contains(query.trim().toLowerCase());
      if (matchCategory && matchQuery) {
        result.add(i);
      }
    }
    return result;
  }

  int get totalItems => cart.values.fold(0, (sum, qty) => sum + qty);

  int get subtotal {
    var sum = 0;
    cart.forEach((index, qty) {
      sum += products[index].price * qty;
    });
    return sum;
  }

  void changeQty(int index, int delta) {
    setState(() {
      final next = (cart[index] ?? 0) + delta;
      if (next <= 0) {
        cart.remove(index);
      } else if (next <= products[index].stock) {
        cart[index] = next;
      }
    });
  }

  void clearCart() {
    setState(() => cart.clear());
  }

  void pay(BuildContext context) {
    if (cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Keranjang masih kosong')),
      );
      return;
    }
    final tax = (subtotal * 0.11).round();
    final total = subtotal + tax;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, size: 48, color: Color(0xFF0B6E4F)),
        title: const Text('Pembayaran Berhasil'),
        content: Text(
          'Total ${rupiah(total)} telah diterima (simulasi).',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              clearCart();
            },
            child: const Text('Transaksi Baru'),
          ),
        ],
      ),
    );
  }

  void openChatbot() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => const ChatSheet(),
    );
  }

  void openCartSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) => SizedBox(
          height: MediaQuery.of(context).size.height * 0.82,
          child: CartPanel(
            cart: cart,
            onChange: (index, delta) {
              changeQty(index, delta);
              setSheet(() {});
            },
            onClear: () {
              clearCart();
              setSheet(() {});
            },
            onPay: () {
              Navigator.of(sheetContext).pop();
              pay(this.context);
            },
          ),
        ),
      ),
    );
  }

  Widget buildCatalog() {
    final indexes = visibleIndexes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              hintText: 'Cari produk atau scan barcode',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                onPressed: () {},
                icon: const Icon(Icons.qr_code_scanner),
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final name = categories[index];
              return ChoiceChip(
                label: Text(name),
                selected: selectedCategory == name,
                onSelected: (_) => setState(() => selectedCategory = name),
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: indexes.isEmpty
              ? const Center(child: Text('Produk tidak ditemukan'))
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisExtent: 184,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: indexes.length,
                  itemBuilder: (context, i) {
                    final index = indexes[i];
                    return ProductCard(
                      product: products[index],
                      qtyInCart: cart[index] ?? 0,
                      onAdd: () => changeQty(index, 1),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget buildBottomBar() {
    final tax = (subtotal * 0.11).round();
    return Material(
      elevation: 12,
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalItems item di keranjang',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      rupiah(subtotal + tax),
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: openCartSheet,
                icon: const Icon(Icons.shopping_cart_checkout),
                label: const Text('Lihat Keranjang'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.inventory_2, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 10),
                const Text(
                  'StockAja',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(width: 10),
                Chip(
                  label: const Text('Kasir'),
                  visualDensity: VisualDensity.compact,
                  backgroundColor: scheme.primaryContainer,
                  side: BorderSide.none,
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: () {},
                icon: const Badge(
                  label: Text('2'),
                  child: Icon(Icons.notifications_outlined),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(right: 16, left: 4),
                child: CircleAvatar(radius: 16, child: Text('B')),
              ),
            ],
          ),
          body: wide
              ? Row(
                  children: [
                    Expanded(child: buildCatalog()),
                    SizedBox(
                      width: 380,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 16, 16, 16),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: CartPanel(
                            cart: cart,
                            onChange: changeQty,
                            onClear: clearCart,
                            onPay: () => pay(context),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : buildCatalog(),
          bottomNavigationBar: wide ? null : buildBottomBar(),
          floatingActionButtonLocation: wide
              ? FloatingActionButtonLocation.startFloat
              : FloatingActionButtonLocation.endFloat,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: openChatbot,
            icon: const Icon(Icons.smart_toy_outlined),
            label: const Text('Asisten StockAja'),
          ),
        );
      },
    );
  }
}

class ProductCard extends StatelessWidget {
  final Product product;
  final int qtyInCart;
  final VoidCallback onAdd;

  const ProductCard({
    super.key,
    required this.product,
    required this.qtyInCart,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final soldOut = product.stock == 0;
    final low = product.stock > 0 && product.stock <= 10;
    final badgeColor = soldOut
        ? Colors.red
        : low
            ? Colors.orange.shade800
            : scheme.primary;
    final badgeText = soldOut ? 'Habis' : 'Stok ${product.stock}';
    final canAdd = !soldOut && qtyInCart < product.stock;

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: canAdd ? onAdd : null,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(product.icon, color: scheme.primary),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      badgeText,
                      style: TextStyle(
                        color: badgeColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      rupiah(product.price),
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (qtyInCart > 0)
                    CircleAvatar(
                      radius: 11,
                      backgroundColor: scheme.primary,
                      child: Text(
                        '$qtyInCart',
                        style: const TextStyle(color: Colors.white, fontSize: 11),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CartPanel extends StatelessWidget {
  final Map<int, int> cart;
  final void Function(int index, int delta) onChange;
  final VoidCallback onClear;
  final VoidCallback onPay;

  const CartPanel({
    super.key,
    required this.cart,
    required this.onChange,
    required this.onClear,
    required this.onPay,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = cart.entries.toList();
    var subtotal = 0;
    for (final entry in entries) {
      subtotal += products[entry.key].price * entry.value;
    }
    final tax = (subtotal * 0.11).round();
    final total = subtotal + tax;

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Keranjang',
                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'TRX-20261127-014',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: entries.isEmpty ? null : onClear,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Kosongkan'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: entries.isEmpty
                ? const Center(child: Text('Belum ada produk dipilih'))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: entries.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final index = entries[i].key;
                      final qty = entries[i].value;
                      final item = products[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: scheme.primaryContainer,
                              child: Icon(item.icon, size: 20, color: scheme.primary),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                  Text(
                                    rupiah(item.price * qty),
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            IconButton.outlined(
                              visualDensity: VisualDensity.compact,
                              onPressed: () => onChange(index, -1),
                              icon: const Icon(Icons.remove, size: 18),
                            ),
                            SizedBox(
                              width: 28,
                              child: Text(
                                '$qty',
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            IconButton.filledTonal(
                              visualDensity: VisualDensity.compact,
                              onPressed: qty < item.stock ? () => onChange(index, 1) : null,
                              icon: const Icon(Icons.add, size: 18),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SummaryRow(label: 'Subtotal', value: rupiah(subtotal)),
                const SizedBox(height: 4),
                SummaryRow(label: 'PPN 11%', value: rupiah(tax)),
                const Divider(height: 20),
                SummaryRow(label: 'Total', value: rupiah(total), bold: true),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onPay,
                    icon: const Icon(Icons.payments_outlined),
                    label: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('Bayar Sekarang'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;

  const SummaryRow({
    super.key,
    required this.label,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final style = bold
        ? Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.w800)
        : Theme.of(context).textTheme.bodyMedium;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(value, style: style),
      ],
    );
  }
}

class ChatSheet extends StatelessWidget {
  const ChatSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final insets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: insets),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: scheme.primary,
                child: const Icon(Icons.smart_toy, color: Colors.white),
              ),
              title: const Text(
                'Asisten StockAja',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: const Text('Online • siap membantu'),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: const [
                  ChatBubble(
                    fromBot: true,
                    text: 'Halo Budi! Saya Asisten StockAja. Ada yang bisa saya bantu?',
                  ),
                  ChatBubble(
                    fromBot: false,
                    text: 'Stok Minyak Goreng 1 L tinggal berapa?',
                  ),
                  ChatBubble(
                    fromBot: true,
                    text:
                        'Stok Minyak Goreng 1 L tersisa 6 unit, di bawah batas minimum 10 unit. Disarankan mengajukan restok ke bagian Gudang.',
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: const [
                  Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ActionChip(label: Text('Cek stok produk')),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ActionChip(label: Text('Produk terlaris hari ini')),
                  ),
                  Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: ActionChip(label: Text('Cara retur barang')),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Tulis pertanyaan Anda',
                        filled: true,
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: () {},
                    icon: const Icon(Icons.send),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatBubble extends StatelessWidget {
  final bool fromBot;
  final String text;

  const ChatBubble({super.key, required this.fromBot, required this.text});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: fromBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: fromBot ? scheme.surfaceContainerHigh : scheme.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          text,
          style: TextStyle(color: fromBot ? scheme.onSurface : Colors.white),
        ),
      ),
    );
  }
}