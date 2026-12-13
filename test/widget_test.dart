import 'package:flutter_test/flutter_test.dart';

import 'package:rickystore/models/product_model.dart';
import 'package:rickystore/providers/cart_provider.dart';
import 'package:rickystore/providers/product_provider.dart';

void main() {
  group('Product Model & Providers Tests', () {
    test('Product.fromJson parses nested rating and numeric values', () {
      final json = {
        'id': 1,
        'title': 'Fjallraven Backpack',
        'price': 109,
        'description': 'A sturdy backpack',
        'category': "men's clothing",
        'image': 'https://fakestoreapi.com/img/test.jpg',
        'rating': {
          'rate': 4,
          'count': 120,
        },
      };

      final product = Product.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Fjallraven Backpack');
      expect(product.price, 109.0);
      expect(product.category, "men's clothing");
      expect(product.rating.rate, 4.0);
      expect(product.rating.count, 120);
    });

    test('CartProvider adds, decrements, removes, and computes total', () {
      final cart = CartProvider();
      const product = Product(
        id: 1,
        title: 'Test Product',
        price: 25.5,
        description: 'Desc',
        category: 'electronics',
        image: 'https://example.com/img.png',
        rating: Rating(rate: 4.5, count: 10),
      );

      cart.addItem(product);
      cart.addItem(product);
      expect(cart.totalQuantity, 2);
      expect(cart.totalPrice, 51.0);

      cart.decrementItem(1);
      expect(cart.totalQuantity, 1);
      expect(cart.totalPrice, 25.5);

      cart.removeItem(1);
      expect(cart.itemList, isEmpty);
      expect(cart.totalPrice, 0.0);
    });

    test('ProductProvider initializes with default filter state', () {
      final provider = ProductProvider();
      expect(provider.selectedCategory, 'All');
      expect(provider.searchQuery, '');
      expect(provider.filteredProducts, isEmpty);
      expect(provider.isLoading, isFalse);
    });
  });
}
