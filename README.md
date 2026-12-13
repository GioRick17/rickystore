# RickyStore

Aplikasi katalog produk dan keranjang belanja berbasis **Flutter** untuk tugas mata kuliah **Framework Mobile**. Aplikasi ini mengambil data produk secara asynchronous dari REST API publik, mem-parsing JSON ke dalam model objek Dart, mengelola state menggunakan **Provider**, serta menampilkannya secara dinamis hingga ke halaman detail dan keranjang belanja.

---

## Fitur Utama

- **Integrasi REST API (`http`)**: Mengambil daftar produk secara real-time dari `https://fakestoreapi.com/products` menggunakan `Future` dan `async/await` dengan penanganan loading, error jaringan (`SocketException`), timeout, serta status code HTTP.
- **Parsing JSON ke Model Dart**: Deserialisasi struktur JSON datar dan objek *nested* (`rating`: `rate` & `count`) ke dalam class `Product` dan `Rating`.
- **State Management (`Provider`)**: Menggunakan `MultiProvider`, `ChangeNotifier`, dan `Consumer` untuk memperbarui UI secara reaktif tanpa `setState` berlebihan.
- **Pencarian & Filter Kategori**: Pencarian produk berdasarkan judul secara real-time serta filter kategori (`All`, `Men's Clothing`, `Women's Clothing`, `Jewelery`, `Electronics`).
- **Tampilan Grid Dinamis & Pull-to-Refresh**: Menampilkan daftar produk dalam `GridView.builder` 2 kolom lengkap dengan gambar (`Image.network` + `loadingBuilder` & `errorBuilder`), harga, dan rating bintang.
- **Halaman Detail Produk**: Menampilkan gambar besar, badge kategori, harga, jumlah ulasan & rating, deskripsi lengkap, serta tombol **Tambah ke Keranjang**.
- **Keranjang Belanja & Checkout**: Menghitung jumlah item pada badge AppBar, menambah/mengurangi kuantitas, menghapus item, menghitung total harga otomatis, dan dialog konfirmasi checkout.

---

## Endpoint API yang Digunakan

- **URL**: `https://fakestoreapi.com/products`
- **Method**: `GET`
- **Struktur Field JSON**:
  - `id` (`int`)
  - `title` (`String`)
  - `price` (`double`)
  - `description` (`String`)
  - `category` (`String`)
  - `image` (`String`)
  - `rating` (`Map<String, dynamic>`):
    - `rate` (`double`)
    - `count` (`int`)

---

## Package & Dependencies

Dikonfigurasi di `pubspec.yaml`:

- `http: ^1.7.0` — melakukan request HTTP ke REST API
- `provider: ^6.1.6` — state management (`ChangeNotifier`, `MultiProvider`, `Consumer`)
- `material_ui: ^1.1.0` — komponen antarmuka Material

---

## Struktur Folder

```text
lib/
├── main.dart                       # Entry point, konfigurasi MultiProvider & tema Material 3
├── models/
│   └── product_model.dart          # Class Product & Rating beserta factory fromJson/toJson
├── providers/
│   ├── product_provider.dart       # Fetch API, state loading/error, filter kategori & search
│   └── cart_provider.dart          # State keranjang belanja, tambah/kurang/hapus & total harga
└── screens/
    ├── home_screen.dart            # Search bar, filter chip, & GridView produk 2 kolom
    ├── detail_screen.dart          # Tampilan detail produk & tombol Tambah ke Keranjang
    └── cart_screen.dart            # Daftar item keranjang, kontrol kuantitas & checkout
test/
└── widget_test.dart                # Unit test untuk Product.fromJson, CartProvider, & ProductProvider
```

---

## Alur Kerja Arsitektur (Model - Provider - Screen)

1. **`HomeScreen.initState()`** memanggil `ProductProvider.fetchProducts()` melalui `WidgetsBinding.instance.addPostFrameCallback` agar aman dari error fase `build()`.
2. **`ProductProvider`** melakukan `http.get`, mem-parsing respons JSON menggunakan `Product.fromJson(...)`, menyimpan hasilnya ke `_allProducts` & `_filteredProducts`, lalu memanggil `notifyListeners()`.
3. **`Consumer<ProductProvider>`** pada `HomeScreen` merespons perubahan state untuk menampilkan `CircularProgressIndicator`, pesan error (dengan tombol *Coba Lagi*), atau `GridView.builder`.
4. Mengetuk kartu produk membuka **`DetailScreen`** dengan mengirim objek `Product`, dan menekan **Tambah ke Keranjang** memperbarui **`CartProvider`** yang langsung tercermin pada badge AppBar dan **`CartScreen`**.

---

## Cara Menjalankan Project

### 1. Prasyarat
- Flutter SDK terpasang (`flutter --version`)
- Emulator Android atau perangkat fisik (USB Debugging aktif) terhubung

### 2. Instalasi & Konfigurasi
```bash
flutter pub get
```

Pastikan izin internet sudah tersedia pada `android/app/src/main/AndroidManifest.xml` (wajib agar request API berjalan saat di-build ke perangkat fisik):
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```

### 3. Menjalankan Aplikasi
Cek perangkat yang terhubung:
```bash
flutter devices
```
Jalankan ke emulator/perangkat Android:
```bash
flutter run -d <device_id>
```

### 4. Analisis & Pengujian
```bash
flutter analyze
flutter test
```
