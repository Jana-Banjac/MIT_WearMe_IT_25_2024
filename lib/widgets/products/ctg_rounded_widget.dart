import 'package:flutter/material.dart';
import 'package:wearme/models/categories_model.dart';
import 'package:wearme/screens/search_screen.dart';

class CategoryRoundedWidget extends StatelessWidget {
  const CategoryRoundedWidget({super.key, required this.category});

  final CategoriesModel category;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.pushNamed(
        context,
        SearchScreen.routeName,
        arguments: category.name,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: CircleAvatar(
              radius: 42,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Image.asset(
                category.image,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  category.name == 'Women'
                      ? Icons.woman
                      : category.name == 'Men'
                      ? Icons.man
                      : Icons.watch,
                  size: 42,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            category.name,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
