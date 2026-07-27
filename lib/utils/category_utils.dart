import 'package:flutter/material.dart';

/// Maps a category string (as stored in Firestore) to an icon and a
/// distinct accent color, used for the colored circles, chips, and chart
/// legends throughout the app. Falls back to a generic icon/color for any
/// custom category the user types in.
class CategoryUtils {
  CategoryUtils._();

  static const Map<String, IconData> _icons = {
    'Food': Icons.restaurant_rounded,
    'Groceries': Icons.local_grocery_store_rounded,
    'Rent': Icons.home_rounded,
    'Transport': Icons.directions_car_rounded,
    'Shopping': Icons.shopping_bag_rounded,
    'Entertainment': Icons.movie_rounded,
    'Health': Icons.favorite_rounded,
    'Utilities': Icons.bolt_rounded,
    'Education': Icons.school_rounded,
    'Travel': Icons.flight_rounded,
    'Salary': Icons.account_balance_wallet_rounded,
    'Freelance': Icons.laptop_mac_rounded,
    'Investment': Icons.trending_up_rounded,
    'Gift': Icons.card_giftcard_rounded,
    'Refund': Icons.replay_rounded,
    'Other': Icons.category_rounded,
  };

  static const Map<String, Color> _colors = {
    'Food': Color(0xFFFF9F43),
    'Groceries': Color(0xFF2ECC71),
    'Rent': Color(0xFF9B59B6),
    'Transport': Color(0xFF3498DB),
    'Shopping': Color(0xFFE84393),
    'Entertainment': Color(0xFFE74C3C),
    'Health': Color(0xFF1ABC9C),
    'Utilities': Color(0xFFF1C40F),
    'Education': Color(0xFF5758BB),
    'Travel': Color(0xFF00B8D9),
    'Salary': Color(0xFF1F9D55),
    'Freelance': Color(0xFF6C5CE7),
    'Investment': Color(0xFF00A86B),
    'Gift': Color(0xFFFF6B9D),
    'Refund': Color(0xFF74B9FF),
    'Other': Color(0xFF95A5A6),
  };

  static IconData iconFor(String category) =>
      _icons[category] ?? Icons.category_rounded;

  static Color colorFor(String category) =>
      _colors[category] ?? const Color(0xFF95A5A6);
}
