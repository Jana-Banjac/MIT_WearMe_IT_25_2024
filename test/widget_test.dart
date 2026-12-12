import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wearme/providers/products_provider.dart';
import 'package:wearme/screens/home_screen.dart';

void main() {
  testWidgets('Home screen displays Latest arrival', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ProductsProvider(),
        child: MaterialApp(
          home: const HomeScreen(),
          routes: {
            '/SearchScreen': (_) => const Scaffold(body: Text('Search')),
          },
        ),
      ),
    );

    await tester.pump();
    expect(find.text('Latest arrival'), findsOneWidget);
  });
}
