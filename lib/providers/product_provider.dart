import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/product_model.dart';

/// Provider untuk mengelola state pengambilan data produk dari REST API,
/// status loading/error, serta fitur pencarian dan filter kategori.
class ProductProvider with ChangeNotifier {
  static const String _apiUrl = 'https://fakestoreapi.com/products';

  // Menyimpan seluruh daftar produk mentah hasil fetch API agar filter tidak merusak data asli.
  List<Product> _allProducts = [];

  // Menyimpan daftar produk hasil kombinasi filter kategori dan kata kunci pencarian.
  List<Product> _filteredProducts = [];

  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'All';
  String _searchQuery = '';

  // Getter bersifat read-only (unmodifiable) agar state hanya diubah melalui method Provider.
  List<Product> get allProducts => List.unmodifiable(_allProducts);
  List<Product> get filteredProducts => List.unmodifiable(_filteredProducts);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;

  /// Daftar kategori yang ditampilkan pada filter chip di halaman utama.
  final List<String> categories = const [
    'All',
    "Men's Clothing",
    "Women's Clothing",
    'Jewelery',
    'Electronics',
  ];

  /// Mengambil data produk secara asynchronous ([Future]) dari FakeStore REST API.
  /// Menggunakan blok `try-catch-finally` untuk menangani error jaringan, timeout, maupun status HTTP.
  Future<void> fetchProducts() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners(); // Memberi tahu UI (Consumer) untuk menampilkan indikator loading.

    try {
      final response = await http
          .get(Uri.parse(_apiUrl))
          .timeout(const Duration(seconds: 15));

      // Status code 200 menandakan respons HTTP GET sukses.
      if (response.statusCode == 200) {
        // Mengubah string JSON menjadi List dinamis, lalu dipetakan ke List<Product>.
        final List<dynamic> decodedData = jsonDecode(response.body) as List<dynamic>;
        _allProducts = decodedData
            .map((item) => Product.fromJson(item as Map<String, dynamic>))
            .toList();
        _applyFilters();
      } else {
        _errorMessage =
            'Gagal memuat data produk (Kode status: ${response.statusCode}).';
      }
    } on SocketException {
      // Menangani kondisi perangkat tidak terhubung ke internet.
      _errorMessage =
          'Tidak ada koneksi internet. Periksa jaringan Anda lalu coba lagi.';
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat mengambil data: $e';
    } finally {
      // Blok finally selalu dijalankan baik fetch berhasil maupun gagal agar loading berhenti.
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Memperbarui kata kunci pencarian dan memfilter ulang daftar produk.
  void searchProducts(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Memperbarui kategori terpilih dan memfilter ulang daftar produk.
  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  /// Menerapkan filter kategori dan pencarian secara bersamaan (case-insensitive)
  /// ke [_allProducts] dan menyimpan hasilnya ke [_filteredProducts].
  void _applyFilters() {
    final normalizedQuery = _searchQuery.trim().toLowerCase();
    final normalizedCategory = _selectedCategory.toLowerCase();

    _filteredProducts = _allProducts.where((product) {
      final matchesCategory = normalizedCategory == 'all' ||
          product.category.toLowerCase() == normalizedCategory;

      final matchesSearch = normalizedQuery.isEmpty ||
          product.title.toLowerCase().contains(normalizedQuery);

      return matchesCategory && matchesSearch;
    }).toList();
  }
}
