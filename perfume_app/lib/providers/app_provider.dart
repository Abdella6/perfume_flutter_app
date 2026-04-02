import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/perfume.dart';
import '../models/brand.dart';

class AppProvider extends ChangeNotifier {
  final _db = DatabaseHelper.instance;

  // ── Loading ───────────────────────────────────────────────
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  // ── Language ──────────────────────────────────────────────
  bool _isArabic = false;
  bool get isArabic => _isArabic;

  Future<void> toggleLanguage() async {
    _isArabic = !_isArabic;
    notifyListeners(); // instant UI switch
    _db.setSetting('isArabic', _isArabic ? '1' : '0'); // background save
  }

  // ── Admin ─────────────────────────────────────────────────
  bool _isAdmin = false;
  bool get isAdmin => _isAdmin;

  void setAdmin(bool value) {
    _isAdmin = value;
    notifyListeners();
  }

  // ── In-memory cache ───────────────────────────────────────
  List<Perfume> _perfumes = [];
  List<Brand> _brands = [];

  List<Perfume> get perfumes => List.unmodifiable(_perfumes);
  List<Brand> get brands => List.unmodifiable(_brands);

  Brand? getBrandById(String id) {
    try {
      return _brands.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Filter / Search ───────────────────────────────────────
  String _selectedBrandFilter = 'all';
  String _searchQuery = '';

  String get selectedBrandFilter => _selectedBrandFilter;
  String get searchQuery => _searchQuery;

  List<Perfume> get filteredPerfumes {
    var list = _perfumes.where((p) => p.isAvailable).toList();
    if (_selectedBrandFilter != 'all') {
      list = list.where((p) => p.brandId == _selectedBrandFilter).toList();
    }
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list
          .where((p) =>
              p.name.toLowerCase().contains(q) ||
              p.nameAr.contains(_searchQuery) ||
              p.inspiredBy.toLowerCase().contains(q) ||
              p.inspiredByAr.contains(_searchQuery))
          .toList();
    }
    return list;
  }

  void setFilter(String brandId) {
    _selectedBrandFilter = brandId;
    notifyListeners();
  }

  void setSearch(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // ── Load ──────────────────────────────────────────────────
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();
    await _db.init();
    _isArabic = _db.getSetting('isArabic') == '1';
    _brands = _db.getAllBrands().map(Brand.fromMap).toList();
    _perfumes = _db.getAllPerfumes().map(Perfume.fromMap).toList();
    _isLoading = false;
    notifyListeners();
  }

  // ── CRUD: Brands ──────────────────────────────────────────
  Future<void> addBrand(Brand brand) async {
    await _db.insertBrand(brand.toMap());
    _brands.add(brand);
    _brands.sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }

  Future<void> updateBrand(Brand updated) async {
    await _db.updateBrand(updated.toMap());
    final idx = _brands.indexWhere((b) => b.id == updated.id);
    if (idx != -1) _brands[idx] = updated;
    notifyListeners();
  }

  Future<void> deleteBrand(String id) async {
    await _db.deleteBrand(id);
    _brands.removeWhere((b) => b.id == id);
    _perfumes = _perfumes
        .map((p) => p.brandId == id ? p.copyWith(brandId: '') : p)
        .toList();
    notifyListeners();
  }

  // ── CRUD: Perfumes ────────────────────────────────────────
  Future<void> addPerfume(Perfume perfume) async {
    await _db.insertPerfume(perfume.toMap());
    _perfumes.add(perfume);
    _perfumes.sort((a, b) => a.name.compareTo(b.name));
    notifyListeners();
  }

  Future<void> updatePerfume(Perfume updated) async {
    await _db.updatePerfume(updated.toMap());
    final idx = _perfumes.indexWhere((p) => p.id == updated.id);
    if (idx != -1) _perfumes[idx] = updated;
    notifyListeners();
  }

  Future<void> deletePerfume(String id) async {
    await _db.deletePerfume(id);
    _perfumes.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  // ── Image helper ──────────────────────────────────────────
  /// Convert a picked image (file path on mobile, bytes on web)
  /// to a base64 string for storage inside the record.
  Future<String> imageToBase64({String? filePath, Uint8List? webBytes}) =>
      DatabaseHelper.imageToBase64(filePath: filePath, webBytes: webBytes);

  getPerfumesByBrand(String id) {}
}
