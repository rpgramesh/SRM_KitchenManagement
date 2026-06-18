import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order.dart' as app;
import '../models/menu_item.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==================== MENU ITEMS (KDS may use for metadata) ====================
  Stream<List<MenuItem>> getMenuItems() {
    return _db
        .collection('menuItems')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MenuItem.fromJson(doc.data()))
            .toList());
  }

  Future<void> addMenuItem(MenuItem item) async {
    DocumentReference docRef;
    
    // If item.id is empty or null, generate a new document ID
    if (item.id.isEmpty) {
      docRef = _db.collection('menuItems').doc();
    } else {
      docRef = _db.collection('menuItems').doc(item.id);
    }
    
    // Create a new MenuItem with the correct ID
    final menuItemWithId = MenuItem(
      id: docRef.id,
      name: item.name,
      description: item.description,
      price: item.price,
      imageUrl: item.imageUrl,
      category: item.category,
      isSpicy: item.isSpicy,
      isVegetarian: item.isVegetarian,
      inStock: item.inStock,
      isRecommended: item.isRecommended,
      hasOffer: item.hasOffer,
    );
    
    await docRef.set(menuItemWithId.toJson());
  }

  Future<void> updateMenuItem(MenuItem item) async {
    await _db.collection('menuItems').doc(item.id).set(
          item.toJson(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteMenuItem(String id) async {
    await _db.collection('menuItems').doc(id).delete();
  }

  // ==================== ORDERS (KDS core) ====================
  Stream<List<app.Order>> getOrders() {
    return _db
        .collection('orders')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => app.Order.fromFirestore(doc))
            .toList());
  }

  // Removed customer-specific and stream helpers not used by KDS

  Future<void> addOrder(app.Order order) async {
    await _db.collection('orders').add(order.toFirestore());
  }

  Future<void> updateOrder(app.Order order) async {
    await _db.collection('orders').doc(order.id).update(order.toFirestore());
  }

  // Removed notification, dasher, waiter, and table operations for KDS-only build

  // ==================== CATEGORIES (optionally used by KDS) ====================
  Stream<QuerySnapshot> getCategories() {
    return _db.collection('categories').snapshots();
  }

  Stream<QuerySnapshot> getMenuItemsByCategory(String category) {
    return _db
        .collection('menuItems')
        .where('category', isEqualTo: category)
        .snapshots();
  }

  Stream<List<MenuItem>> getMenuItemsByCategoryAsList(String category) {
    return _db
        .collection('menuItems')
        .where('category', isEqualTo: category)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => MenuItem.fromJson(doc.data())).toList());
  }

  // Order Operations for Waiters
  Future<String> createOrder(Map<String, dynamic> orderData) async {
    final docRef = await _db.collection('orders').add(orderData);
    return docRef.id;
  }

  Future<void> updateWaiterOrder(
      String orderId, Map<String, dynamic> updates) async {
    await _db.collection('orders').doc(orderId).update(updates);
  }

  // Removed waiter/notification-specific streams for KDS-only build

  // Removed non-KDS route fetches
}
