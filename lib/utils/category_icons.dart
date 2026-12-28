import 'package:flutter/material.dart';

const Map<String, IconData> kCategoryIcons = {
  'restaurant': Icons.restaurant,
  'transport': Icons.directions_bus,
  'bills': Icons.receipt_long,
  'shopping': Icons.shopping_bag_outlined,
  'health': Icons.medical_services_outlined,
  'salary': Icons.payments_outlined,
  'refund': Icons.replay,
  'home': Icons.home_outlined,
  'education': Icons.school_outlined,
  'fun': Icons.sports_esports_outlined,
  'travel': Icons.flight_takeoff,
  'gift': Icons.card_giftcard,
  'work': Icons.work_outline,
  'star': Icons.star_outline,
  'heart': Icons.favorite_border,
};

IconData categoryIcon(String key) => kCategoryIcons[key] ?? Icons.category_outlined;
