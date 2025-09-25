import 'package:flutter/material.dart';


/// Simple models
class Product {
  final String id;
  final String title;
  final String description;
  final double price;
  final String category;
  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
  });
}
class CartItem {
  final String id;
  final Product product;
  int quantity;

  CartItem({required this.id, required this.product, this.quantity = 1});
}

class Order {
  final String id;
  final List<CartItem> items;
  final DateTime date;

  Order({required this.id, required this.items, required this.date});
}