import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/product_icons.dart';
import '../../core/constants/product_images.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/rupiah_input_formatter.dart';
import '../../core/utils/snackbar_helper.dart';
import '../../models/product_model.dart';
import '../../providers/product_provider.dart';
import '../../services/product_service.dart';
import 'product_image.dart';
import 'stock_status_chip.dart';

Future<void> showAddProductSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
      ),
      child: const AddProductSheet(),
    ),
  );
}

class AddProductSheet extends StatefulWidget {
  const AddProductSheet({super.key});

  @override
  State<AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends State<AddProductSheet> {
  static const int maxPrice = 100000000;
  static const int maxStock = 100000;
  static const int maxMinStock = 1000;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController stockController = TextEditingController();
  final TextEditingController minStockController = TextEditingController();

  late final List<String> categories = AppConstants.productCategories
      .where((category) => category != AppConstants.allCategories)
      .toList();
  late final Future<List<String>> imagesFuture = ProductImages.available();

  String? category;
  IconData? selectedIcon;
  String? selectedImage;
  bool submitting = false;
  String? errorMessage;

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    stockController.dispose();
    minStockController.dispose();
    super.dispose();
  }

  int get price => int.tryParse(priceController.text.replaceAll('.', '')) ?? 0;

  int get stock => int.tryParse(stockController.text.trim()) ?? 0;

  int get minStock =>
      int.tryParse(minStockController.text.trim()) ?? ProductModel.defaultMinStock;

  IconData get effectiveIcon => selectedIcon ?? ProductIcons.defaultFor(category);

  void onFieldChanged() {
    setState(() => errorMessage = null);
  }

  String? validateName(String? value) {
    final text = ProductModel.cleanName(value ?? '');
    if (text.isEmpty) return 'Nama produk wajib diisi';
    if (text.length < 2) return 'Nama produk minimal 2 karakter';
    if (context.read<ProductProvider>().isNameTaken(text)) {
      return 'Produk "$text" sudah ada. Gunakan nama lain';
    }
    return null;
  }

  String? validatePrice(String? value) {
    final digits = (value ?? '').replaceAll('.', '').trim();
    if (digits.isEmpty) return 'Harga jual wajib diisi';
    final parsed = int.tryParse(digits);
    if (parsed == null) return 'Harga harus berupa angka';
    if (parsed <= 0) return 'Harga harus lebih dari 0';
    if (parsed > maxPrice) return 'Harga maksimal Rp 100.000.000';
    return null;
  }

  String? validateStock(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return 'Isi 0 jika belum ada stok';
    final parsed = int.tryParse(text);
    if (parsed == null) return 'Harus berupa angka bulat';
    if (parsed < 0) return 'Tidak boleh negatif';
    if (parsed > maxStock) return 'Maksimal 100.000';
    return null;
  }

  String? validateMinStock(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final parsed = int.tryParse(text);
    if (parsed == null) return 'Harus berupa angka bulat';
    if (parsed < 0) return 'Tidak boleh negatif';
    if (parsed > maxMinStock) return 'Maksimal 1.000';
    return null;
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();
    if (!formKey.currentState!.validate()) return;
    final provider = context.read<ProductProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    setState(() {
      submitting = true;
      errorMessage = null;
    });
    try {
      final created = await provider.addProduct(
        name: nameController.text,
        category: category!,
        price: price,
        stock: stock,
        minStock: minStock,
        icon: effectiveIcon,
        imageAsset: selectedImage,
      );
      navigator.pop();
      showSnackOn(
        messenger,
        'Produk "${created.name}" berhasil ditambahkan',
        type: SnackType.success,
      );
    } on ProductException catch (error) {
      if (!mounted) return;
      setState(() {
        submitting = false;
        errorMessage = error.message;
      });
    }
  }

  InputDecoration decoration({
    required String label,
    IconData? icon,
    String? prefix,
    String? suffix,
    String? hint,
    String? helper,
  }) {
    OutlineInputBorder border(Color color, [double width = 1]) {
      return OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );
    }

    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helper,
      prefixIcon: icon == null ? null : Icon(icon),
      prefixText: prefix,
      suffixText: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      disabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary, 1.8),
      errorBorder: border(AppColors.danger),
      focusedErrorBorder: border(AppColors.danger, 1.8),
    );
  }

  Widget buildPreview() {
    final name = ProductModel.cleanName(nameController.text);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ProductImage(
            imageAsset: selectedImage,
            icon: effectiveIcon,
            height: 48,
            radius: 14,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'Nama produk' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: name.isEmpty ? AppColors.textMuted : AppColors.textDark,
                  ),
                ),
                Text(
                  '${category ?? 'Kategori'} • ${rupiah(price)} • Min. $minStock',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          StockStatusChip(stock: stock),
        ],
      ),
    );
  }

  Widget buildImagePicker() {
    return FutureBuilder<List<String>>(
      future: imagesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(
            height: 60,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2.5)),
          );
        }
        final images = snapshot.data ?? const <String>[];
        if (images.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline, size: 18, color: AppColors.textMuted),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Belum ada gambar di folder assets/images/products/. Produk akan memakai ikon.',
                    style: TextStyle(fontSize: 12.5, color: AppColors.textMuted),
                  ),
                ),
              ],
            ),
          );
        }
        return SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length + 1,
            separatorBuilder: (context, index) => const SizedBox(width: 6),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _ImageChoice(
                  label: 'Tanpa gambar',
                  selected: selectedImage == null,
                  onTap: submitting ? null : () => setState(() => selectedImage = null),
                  child: const Icon(
                    Icons.hide_image_outlined,
                    color: AppColors.textMuted,
                  ),
                );
              }
              final path = images[index - 1];
              return _ImageChoice(
                label: ProductImages.labelOf(path),
                selected: selectedImage == path,
                onTap: submitting ? null : () => setState(() => selectedImage = path),
                child: ProductImage(
                  imageAsset: path,
                  icon: effectiveIcon,
                  height: 56,
                  radius: 12,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget buildIconPicker() {
    return SizedBox(
      height: 82,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: ProductIcons.presets.length + 1,
        separatorBuilder: (context, index) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          if (index == 0) {
            return _IconChoice(
              icon: ProductIcons.defaultFor(category),
              label: 'Otomatis',
              selected: selectedIcon == null,
              onTap: submitting ? null : () => setState(() => selectedIcon = null),
            );
          }
          final preset = ProductIcons.presets[index - 1];
          return _IconChoice(
            icon: preset.icon,
            label: preset.label,
            selected: selectedIcon == preset.icon,
            onTap: submitting
                ? null
                : () => setState(() => selectedIcon = preset.icon),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.add_box_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Produk Baru',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textDark,
                            ),
                          ),
                          Text(
                            'Lengkapi data untuk menambah ke katalog',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                TextFormField(
                  controller: nameController,
                  enabled: !submitting,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [LengthLimitingTextInputFormatter(60)],
                  validator: validateName,
                  onChanged: (_) => onFieldChanged(),
                  decoration: decoration(
                    label: 'Nama produk',
                    icon: Icons.label_outline,
                  ),
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  isExpanded: true,
                  borderRadius: BorderRadius.circular(12),
                  decoration: decoration(
                    label: 'Kategori',
                    icon: Icons.category_outlined,
                  ),
                  items: [
                    for (final item in categories)
                      DropdownMenuItem<String>(value: item, child: Text(item)),
                  ],
                  onChanged: submitting
                      ? null
                      : (value) => setState(() {
                            category = value;
                            errorMessage = null;
                          }),
                  validator: (value) =>
                      value == null ? 'Pilih kategori produk' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: priceController,
                  enabled: !submitting,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [RupiahInputFormatter()],
                  validator: validatePrice,
                  onChanged: (_) => onFieldChanged(),
                  decoration: decoration(
                    label: 'Harga jual',
                    icon: Icons.sell_outlined,
                    prefix: 'Rp ',
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: stockController,
                        enabled: !submitting,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        validator: validateStock,
                        onChanged: (_) => onFieldChanged(),
                        decoration: decoration(
                          label: 'Stok awal',
                          suffix: 'unit',
                          hint: '0',
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: minStockController,
                        enabled: !submitting,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.done,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: validateMinStock,
                        onChanged: (_) => onFieldChanged(),
                        onFieldSubmitted: (_) => submit(),
                        decoration: decoration(
                          label: 'Batas minimum',
                          suffix: 'unit',
                          hint: '${ProductModel.defaultMinStock}',
                          helper: 'Kosong = ${ProductModel.defaultMinStock}',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Gambar produk',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                buildImagePicker(),
                const SizedBox(height: 14),
                const Text(
                  'Ikon produk (dipakai jika tanpa gambar)',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                buildIconPicker(),
                const SizedBox(height: 10),
                const Text(
                  'Pratinjau',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
                const SizedBox(height: 8),
                buildPreview(),
                if (errorMessage != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 20,
                          color: AppColors.danger,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMessage!,
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            submitting ? null : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: FilledButton.icon(
                        onPressed: submitting ? null : submit,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          minimumSize: const Size(0, 52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: const Text('Simpan Produk'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageChoice extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Widget child;

  const _ImageChoice({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 62,
              height: 62,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: selected ? 2 : 1,
                ),
              ),
              child: child,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IconChoice extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const _IconChoice({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary.withValues(alpha: 0.1)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? AppColors.primary : AppColors.border,
                  width: selected ? 1.8 : 1,
                ),
              ),
              child: Icon(
                icon,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? AppColors.primary : AppColors.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}