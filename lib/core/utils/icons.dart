import 'package:flutter/material.dart';

const Map<String, IconData> kIcons = {
  'salary': Icons.payments_rounded,
  'business': Icons.storefront_rounded,
  'bonus': Icons.stars_rounded,
  'gift': Icons.redeem_rounded,
  'freelance': Icons.laptop_mac_rounded,
  'other': Icons.more_horiz_rounded,
  'food': Icons.restaurant_rounded,
  'transport': Icons.directions_car_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'home': Icons.home_rounded,
  'bill': Icons.receipt_long_rounded,
  'education': Icons.school_rounded,
  'health': Icons.medical_services_rounded,
  'fun': Icons.movie_rounded,
  'pets': Icons.pets_rounded,
  'travel': Icons.flight_rounded,
  'savings': Icons.savings_rounded,
  'fitness': Icons.fitness_center_rounded,
  'cafe': Icons.local_cafe_rounded,
  'phone': Icons.phone_android_rounded,
};
IconData iconOf(String key) => kIcons[key] ?? Icons.category_rounded;
