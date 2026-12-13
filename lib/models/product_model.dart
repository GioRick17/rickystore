/// Model untuk merepresentasikan objek nested `rating` dari JSON FakeStore API.
class Rating {
  /// Skor rata-rata penilaian produk (contoh: 4.5).
  final double rate;

  /// Jumlah pengguna yang memberikan penilaian.
  final int count;

  const Rating({
    required this.rate,
    required this.count,
  });

  /// Factory constructor untuk mendeserialisasi Map JSON menjadi objek [Rating].
  /// Nilai dikonversi via [num] agar aman baik saat API mengirim `int` maupun `double`.
  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }

  /// Mengubah objek [Rating] kembali menjadi Map JSON.
  Map<String, dynamic> toJson() {
    return {
      'rate': rate,
      'count': count,
    };
  }
}

/// Model data utama untuk setiap produk dari endpoint `https://fakestoreapi.com/products`.
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;

  /// Objek nested yang menampung rating dan jumlah ulasan produk.
  final Rating rating;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
  });

  /// Factory constructor untuk mem-parsing JSON produk dari REST API menjadi objek Dart [Product].
  /// Dilengkapi fallback nilai default agar tetap aman terhadap null-safety.
  factory Product.fromJson(Map<String, dynamic> json) {
    final ratingJson = json['rating'];
    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      category: json['category'] as String? ?? '',
      image: json['image'] as String? ?? '',
      // Memastikan field nested `rating` bertipe Map sebelum diparsing ke Rating.fromJson.
      rating: ratingJson is Map<String, dynamic>
          ? Rating.fromJson(ratingJson)
          : const Rating(rate: 0.0, count: 0),
    );
  }

  /// Mengubah objek [Product] menjadi Map JSON (serialisasi).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'rating': rating.toJson(),
    };
  }
}
