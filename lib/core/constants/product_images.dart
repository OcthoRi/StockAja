import 'package:flutter/services.dart';

class ProductImages {
  static const String folder = 'assets/images/products/';
  static const List<String> extensions = ['.png', '.jpg', '.jpeg', '.webp'];

  static List<String>? _cache;

  static Future<List<String>> available() async {
    final cached = _cache;
    if (cached != null) return cached;
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final list = manifest
          .listAssets()
          .where(
            (path) =>
                path.startsWith(folder) &&
                extensions.any((ext) => path.toLowerCase().endsWith(ext)),
          )
          .toList()
        ..sort();
      _cache = list;
      return list;
    } catch (_) {
      return const <String>[];
    }
  }

  static String labelOf(String path) {
    final file = path.split('/').last;
    final dot = file.lastIndexOf('.');
    final base = dot > 0 ? file.substring(0, dot) : file;
    final text = base.replaceAll(RegExp(r'[_-]+'), ' ').trim();
    if (text.isEmpty) return base;
    return text[0].toUpperCase() + text.substring(1);
  }
}