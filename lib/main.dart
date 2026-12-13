import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/theme_data.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/viewed_recently_provider.dart';
import 'package:wearme/providers/wishlist_provider.dart';
import 'package:wearme/screens/cart/cart_screen.dart';
import 'package:wearme/screens/home_screen.dart';
import 'package:wearme/screens/inner_screen/product_details_screen.dart';
import 'package:wearme/screens/inner_screen/orders/orders_screen.dart';
import 'package:wearme/screens/inner_screen/view_recently.dart';
import 'package:wearme/screens/inner_screen/wishlist.dart';
import 'package:wearme/screens/profile_screen.dart';
import 'package:wearme/screens/root_screen.dart';
import 'package:wearme/screens/search_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final Future<bool> _firebaseInitialization;

  @override
  void initState() {
    super.initState();
    _firebaseInitialization = _initializeFirebase();
  }

  Future<bool> _initializeFirebase() async {
    try {
      await Firebase.initializeApp();
      return true;
    } on FirebaseException {
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: _firebaseInitialization,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(body: Center(child: CircularProgressIndicator())),
          );
        }

        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => ProductsProvider()),
            ChangeNotifierProvider(
              create: (context) => CartProvider(
                productsProvider: context.read<ProductsProvider>(),
              ),
            ),
            ChangeNotifierProvider(create: (_) => WishlistProvider()),
            ChangeNotifierProvider(create: (_) => ViewedRecentlyProvider()),
          ],
          child: Builder(
            builder: (context) => MaterialApp(
              debugShowCheckedModeBanner: false,
              title: 'WearMe',
              theme: Styles.themeData(context: context),
              home: const RootScreen(),
              routes: {
                RootScreen.routeName: (_) => const RootScreen(),
                HomeScreen.routeName: (_) => const HomeScreen(),
                SearchScreen.routeName: (_) => const SearchScreen(),
                CartScreen.routeName: (_) => const CartScreen(),
                ProfileScreen.routeName: (_) => const ProfileScreen(),
                WishlistScreen.routeName: (_) => const WishlistScreen(),
                ViewedRecentlyScreen.routeName: (_) =>
                    const ViewedRecentlyScreen(),
                OrdersScreen.routeName: (_) => const OrdersScreen(),
                ProductDetailsScreen.routeName: (_) =>
                    const ProductDetailsScreen(),
              },
            ),
          ),
        );
      },
    );
  }
}
