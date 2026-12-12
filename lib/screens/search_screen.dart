import 'package:flutter/material.dart';
import 'package:wearme/widgets/title_text.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  static const routeName = '/SearchScreen';

  @override
  Widget build(BuildContext context) {
    final category = ModalRoute.of(context)?.settings.arguments as String?;
    return Scaffold(
      appBar: AppBar(
        title: Text(category == null ? 'Search' : 'Search: $category'),
      ),
      body: Center(
        child: TitlesTextWidget(
          label: category == null ? 'Search products' : 'Category: $category',
        ),
      ),
    );
  }
}
