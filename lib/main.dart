import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'screens/home_screen.dart';

/// entry point aplikasi Flutter RickyStore.
void main() {
  runApp(const MyApp());
}

/// Root widget aplikasi yang mengonfigurasi state management global dan tema Material 3.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider mendaftarkan beberapa ChangeNotifier sekaligus di level root
    // agar seluruh halaman (HomeScreen, DetailScreen, CartScreen) dapat mengakses
    // ProductProvider dan CartProvider secara reaktif.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'RickyStore',
        debugShowCheckedModeBanner: false,
        // Mengaktifkan Material 3 dengan skema warna otomatis berbasis seedColor.
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            scrolledUnderElevation: 2,
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
