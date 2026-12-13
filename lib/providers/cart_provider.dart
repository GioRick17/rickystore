import 'package:flutter/foundation.dart';

import '../models/product_model.dart';

/// Model item di dalam keranjang belanja yang memasangkan [Product] dengan jumlahnya ([quantity]).
class CartItem {
  final Product product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  /// Menghitung subtotal harga untuk satu jenis produk.
  double get subtotal => product.price * quantity;
}

/// Provider untuk mengelola state keranjang belanja (tambah, kurang, hapus, total harga).
class CartProvider with ChangeNotifier {
  // Menggunakan Map dengan key `product.id` agar pengecekan duplikat item berjalan cepat O(1).
  final Map<int, CartItem> _items = {};

  Map<int, CartItem> get items => Map.unmodifiable(_items);

  /// Mengembalikan seluruh item keranjang sebagai List untuk dirender pada ListView.
  List<CartItem> get itemList => _items.values.toList();

  /// Jumlah jenis produk unik yang ada di keranjang.
  int get uniqueItemCount => _items.length;

  /// Total keseluruhan kuantitas barang di keranjang (digunakan pada badge AppBar).
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);

  /// Total harga seluruh barang di keranjang.
  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.subtotal);

  /// Menambahkan produk ke keranjang; jika sudah ada, kuantitas ditambah 1.
  void addItem(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += 1;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners(); // Memperbarui badge dan halaman keranjang secara otomatis.
  }

  /// Mengurangi jumlah item sebesar 1; jika sisa 1 lalu dikurangi, item dihapus dari keranjang.
  void decrementItem(int productId) {
    if (!_items.containsKey(productId)) return;

    if (_items[productId]!.quantity > 1) {
      _items[productId]!.quantity -= 1;
    } else {
      _items.remove(productId);
    }
    notifyListeners();
  }

  /// Menghapus satu produk sepenuhnya dari keranjang berdasarkan [productId].
  void removeItem(int productId) {
    if (_items.remove(productId) != null) {
      notifyListeners();
    }
  }

  /// Mengosongkan seluruh isi keranjang (misalnya setelah checkout berhasil).
  void clearCart() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
