import 'package:material_ui/material_ui.dart';

const categoryIcons = <String, IconData>{
  'restaurant': Icons.restaurant_rounded,
  'commute': Icons.directions_subway_rounded,
  'liquor': Icons.local_bar_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'daily': Icons.shopping_basket_rounded,
  'fun': Icons.sports_esports_rounded,
  'medical': Icons.medical_services_rounded,
  'other': Icons.more_horiz_rounded,
  'coffee': Icons.coffee_rounded,
  'home': Icons.home_rounded,
  'phone': Icons.smartphone_rounded,
  'gift': Icons.card_giftcard_rounded,
  'pet': Icons.pets_rounded,
  'book': Icons.menu_book_rounded,
  'car': Icons.directions_car_rounded,
  'flight': Icons.flight_rounded,
};

const categoryPalette = <int>[
  0xFFE07A3D,
  0xFF3D7CC9,
  0xFF8C4A3A,
  0xFFC45C86,
  0xFF2F8F78,
  0xFF6C5CE7,
  0xFFD1544A,
  0xFF7A736A,
  0xFFC4962C,
  0xFF3E8E9A,
];

IconData iconFor(String key) => categoryIcons[key] ?? Icons.circle_outlined;
