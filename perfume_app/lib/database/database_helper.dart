import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'seed_data.dart';

/// Cross-platform Hive database.
/// Images are stored as base64 strings INSIDE each brand/perfume record.
/// This means one atomic write per save — no separate images box needed.
/// Works identically on Web (IndexedDB), Android, iOS and Desktop.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _boxBrands   = 'brands';
  static const _boxPerfumes = 'perfumes';
  static const _boxSettings = 'settings';

  bool _initialized = false;

  // ── Init ───────────────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();
    await Hive.openBox(_boxBrands);
    await Hive.openBox(_boxPerfumes);
    await Hive.openBox(_boxSettings);
    _initialized = true;
    if (Hive.box(_boxBrands).isEmpty) await _seed();
  }

  Box get _brands   => Hive.box(_boxBrands);
  Box get _perfumes => Hive.box(_boxPerfumes);
  Box get _settings => Hive.box(_boxSettings);

  // ── Settings ───────────────────────────────────────────────
  String? getSetting(String key) => _settings.get(key) as String?;
  Future<void> setSetting(String key, String value) =>
      _settings.put(key, value);

  // ── Safe map conversion ────────────────────────────────────
  /// Hive returns Map<dynamic,dynamic> from plain Box.
  /// Convert every key safely to Map<String, dynamic>.
  static Map<String, dynamic> _safe(dynamic raw) {
    if (raw == null) return {};
    if (raw is Map<String, dynamic>) return Map<String, dynamic>.from(raw);
    return Map<String, dynamic>.fromEntries(
      (raw as Map).entries.map((e) => MapEntry(e.key.toString(), e.value)),
    );
  }

  // ── Brands CRUD ────────────────────────────────────────────
  List<Map<String, dynamic>> getAllBrands() {
    final list = _brands.values
        .map(_safe)
        .where((m) => (m['id'] ?? '').toString().isNotEmpty)
        .toList();
    list.sort((a, b) => a['name'].toString().compareTo(b['name'].toString()));
    return list;
  }

  Future<void> insertBrand(Map<String, dynamic> b) async {
    await _brands.put(b['id'], b);
  }

  Future<void> updateBrand(Map<String, dynamic> b) async {
    await _brands.put(b['id'], b);
  }

  Future<void> deleteBrand(String id) async {
    await _brands.delete(id);
    for (final key in _perfumes.keys.toList()) {
      final pf = _safe(_perfumes.get(key));
      if (pf['brandId'] == id) {
        pf['brandId'] = '';
        await _perfumes.put(key, pf);
      }
    }
  }

  // ── Perfumes CRUD ──────────────────────────────────────────
  List<Map<String, dynamic>> getAllPerfumes() {
    final list = _perfumes.values
        .map(_safe)
        .where((m) => (m['id'] ?? '').toString().isNotEmpty)
        .toList();
    list.sort((a, b) => a['name'].toString().compareTo(b['name'].toString()));
    return list;
  }

  List<Map<String, dynamic>> getPerfumesByBrand(String brandId) =>
      getAllPerfumes().where((m) => m['brandId'] == brandId).toList();

  Future<void> insertPerfume(Map<String, dynamic> pf) async {
    await _perfumes.put(pf['id'], pf);
  }

  Future<void> updatePerfume(Map<String, dynamic> pf) async {
    await _perfumes.put(pf['id'], pf);
  }

  Future<void> deletePerfume(String id) async {
    await _perfumes.delete(id);
  }

  // ── Image Storage ──────────────────────────────────────────
  /// Converts a picked image into a base64 string stored directly
  /// inside the record map under the key 'imageBase64'.
  /// On web: bytes come directly from the picker.
  /// On mobile: bytes are read from the file path.
  /// Returns base64 string, or empty string on failure.
  static Future<String> imageToBase64({
    String? filePath,
    Uint8List? webBytes,
  }) async {
    try {
      Uint8List bytes;
      if (kIsWeb) {
        if (webBytes == null || webBytes.isEmpty) return '';
        bytes = webBytes;
      } else {
        if (filePath == null || filePath.isEmpty) return '';
        final file = File(filePath);
        if (!await file.exists()) return '';
        bytes = await file.readAsBytes();
      }
      // Resize protection — skip if > 5 MB (would bloat Hive entry)
      if (bytes.length > 5 * 1024 * 1024) {
        return '';
      }
      return base64Encode(bytes);
    } catch (e) {
      return '';
    }
  }

  /// Decode base64 back to bytes for display.
  static Uint8List? base64ToBytes(String? b64) {
    if (b64 == null || b64.isEmpty) return null;
    try { return base64Decode(b64); } catch (_) { return null; }
  }

  // ── Seed ───────────────────────────────────────────────────
  Future<void> _seed() async {
    for (final b  in SeedData.brands)   await _brands.put(b['id'], b);
    for (final pf in SeedData.perfumes) await _perfumes.put(pf['id'], pf);
  }
}
