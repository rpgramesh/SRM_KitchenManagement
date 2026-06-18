import '../models/menu_item.dart';
import '../models/kds_station.dart';

// Basic category-to-station mapping. In production, consider persisting to Firestore.
const Map<String, KdsStation> _categoryStationMap = {
  'Starters': KdsStation.prep,
  'Main Course': KdsStation.grill,
  'Rice': KdsStation.prep,
  'Breads': KdsStation.tandoor,
  'Desserts': KdsStation.dessert,
  'Beverages': KdsStation.beverages,
  'Sides': KdsStation.prep,
  'Salads': KdsStation.prep,
  'Soups': KdsStation.prep,
  'Specials': KdsStation.grill,
};

// Default prep time estimates by category (minutes)
const Map<String, int> _categoryPrepMinutes = {
  'Starters': 8,
  'Main Course': 15,
  'Rice': 10,
  'Breads': 6,
  'Desserts': 5,
  'Beverages': 3,
  'Sides': 6,
  'Salads': 5,
  'Soups': 8,
  'Specials': 18,
};

KdsStation stationForMenuItem(MenuItem item) {
  return _categoryStationMap[item.category] ?? KdsStation.prep;
}

int estimatedPrepMinutesForCategory(String category) {
  return _categoryPrepMinutes[category] ?? 8;
}

