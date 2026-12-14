import 'package:flutter/material.dart' show IconData;

class CategoriesModel {
  CategoriesModel({required this.id, required this.name, required this.icon});

  final String id;
  final String name;
  final IconData icon;
}
