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
    'Food': Color(0xFFE39B6B),
    'Groceries': Color(0xFF6DB38C),
    'Rent': Color(0xFF9A88C9),
    'Transport': Color(0xFF6E9BD1),
    'Shopping': Color(0xFFD987A8),
    'Entertainment': Color(0xFFD97C7C),
    'Health': Color(0xFF5DB5A8),
    'Utilities': Color(0xFFD4AC55),
    'Education': Color(0xFF7F8CCF),
    'Travel': Color(0xFF5FAFC9),
    'Salary': Color(0xFF4FA88A),
    'Freelance': Color(0xFF8F86C9),
    'Investment': Color(0xFF5AA58C),
    'Gift': Color(0xFFDB8FB0),
    'Refund': Color(0xFF7DAAD6),
    'Other': Color(0xFF98A2B3),
  };

  static IconData iconFor(String category) =>
      _icons[category] ?? Icons.category_rounded;

  static Color colorFor(String category) =>
      _colors[category] ?? const Color(0xFF98A2B3);
}
