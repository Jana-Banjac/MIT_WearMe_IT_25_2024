import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wearme/consts/theme_data.dart';
import 'package:wearme/firebase_options.dart';
import 'package:wearme/providers/cart_provider.dart';
import 'package:wearme/providers/orders_provider.dart';
import 'package:wearme/providers/posts_provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/providers/reviews_provider.dart';
import 'package:wearme/providers/user_provider.dart';
import 'package:wearme/providers/viewed_recently_provider.dart';
import 'package:wearme/providers/wishlist_provider.dart';
import 'package:wearme/screens/auth/forgot_password.dart';
import 'package:wearme/screens/auth/login.dart';
import 'package:wearme/screens/auth/register.dart';
import 'package:wearme/screens/cart/cart_screen.dart';
import 'package:wearme/screens/checkout/checkout_screen.dart';
import 'package:wearme/screens/home_screen.dart';
import 'package:wearme/screens/inner_screen/orders/orders_screen.dart';
import 'package:wearme/screens/inner_screen/posts/add_edit_post_screen.dart';
import 'package:wearme/screens/inner_screen/posts/posts_screen.dart';
import 'package:wearme/screens/inner_screen/product_details_screen.dart';
import 'package:wearme/screens/inner_screen/view_recently.dart';
import 'package:wearme/screens/inner_screen/wishlist.dart';
import 'package:wearme/screens/profile_screen.dart';
import 'package:wearme/screens/root_screen.dart';
import 'package:wearme/screens/search_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(
          create: (_) => ProductsProvider()..listenToProducts(),
        ),
        ChangeNotifierProvider(
          create: (context) => CartProvider(
            productsProvider: context.read<ProductsProvider>(),
          ),
        ),
        ChangeNotifierProvider(create: (_) => WishlistProvider()),
        ChangeNotifierProvider(create: (_) => ViewedRecentlyProvider()),
        ChangeNotifierProvider(create: (_) => OrdersProvider()),
        ChangeNotifierProvider(create: (_) => PostsProvider()),
        ChangeNotifierProvider(create: (_) => ReviewsProvider()),
      ],
      child: const _WearMeApp(),
    );
  }
}

class _WearMeApp extends StatefulWidget {
  const _WearMeApp();

  @override
  State<_WearMeApp> createState() => _WearMeAppState();
}

class _WearMeAppState extends State<_WearMeApp> {
  StreamSubscription<User?>? _authSubscription;

  @override
  void initState() {
    super.initState();
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(
      (user) {
        if (!mounted) return;
        if (user == null) {
          context.read<UserProvider>().clear();
          context.read<CartProvider>().clearLocalCart(persist: false);
          context.read<WishlistProvider>().clearLocalWishlist(persist: false);
          context.read<ViewedRecentlyProvider>().clearViewed();
          return;
        }
        unawaited(_loadSignedInData());
      },
      onError: (Object error, StackTrace stackTrace) {
        FlutterError.reportError(
          FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'WearMe auth state',
          ),
        );
      },
    );
  }

  Future<void> _loadSignedInData() async {
    final userProvider = context.read<UserProvider>();
    try {
      await userProvider.fetchUserInfo();
      if (!mounted || userProvider.getUserModel == null) return;
      await Future.wait([
        context.read<CartProvider>().fetchCart(),
        context.read<WishlistProvider>().fetchWishlist(),
      ]);
    } catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'WearMe account data hydration',
        ),
      );
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'WearMe',
      theme: Styles.themeData(context: context),
      home: currentUser == null ? const LoginScreen() : const RootScreen(),
      routes: {
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        ForgotPasswordScreen.routeName: (_) => const ForgotPasswordScreen(),
        RootScreen.routeName: (_) => const RootScreen(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        SearchScreen.routeName: (_) => const SearchScreen(),
        CartScreen.routeName: (_) => const CartScreen(),
        ProfileScreen.routeName: (_) => const ProfileScreen(),
        WishlistScreen.routeName: (_) => const WishlistScreen(),
        ViewedRecentlyScreen.routeName: (_) => const ViewedRecentlyScreen(),
        OrdersScreen.routeName: (_) => const OrdersScreen(),
        ProductDetailsScreen.routeName: (_) => const ProductDetailsScreen(),
        CheckoutScreen.routeName: (_) => const CheckoutScreen(),
        PostsScreen.routeName: (_) => const PostsScreen(),
        AddEditPostScreen.routeName: (_) => const AddEditPostScreen(),
      },
    );
  }
}
