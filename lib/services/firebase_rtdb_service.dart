import 'package:firebase_database/firebase_database.dart';

class FirebaseRTDBService {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  // ---------- DIET PLANS ----------
  Future<void> addDietPlan(Map<String, dynamic> plan) async {
    await _db.child('diet_plans').push().set(plan);
  }

  DatabaseReference getDietPlans() {
    return _db.child('diet_plans');
  }

  // ---------- PACKAGES ----------
  Future<void> addPackage(Map<String, dynamic> package) async {
    await _db.child('packages').push().set(package);
  }

  DatabaseReference getPackages() {
    return _db.child('packages');
  }

  // ---------- USERS ----------
  Future<void> addUser(String userId, Map<String, dynamic> user) async {
    await _db.child('users/$userId').set(user);
  }

  DatabaseReference getUsers() {
    return _db.child('users');
  }

  Future<DataSnapshot> getUser(String userId) async {
    return await _db.child('users/$userId').get();
  }

  // ---------- CART ITEMS ----------
  Future<void> addCartItem(String userId, Map<String, dynamic> item) async {
    await _db.child('cart_items/$userId').push().set(item);
  }

  DatabaseReference getCartItems(String userId) {
    return _db.child('cart_items/$userId');
  }

  Future<void> clearCart(String userId) async {
    await _db.child('cart_items/$userId').remove();
  }

  // ---------- SYNC HELPERS ----------
  Future<void> syncDietPlansToFirebase(List<Map<String, dynamic>> plans) async {
    for (var plan in plans) {
      await _db.child('diet_plans/${plan['id']}').set(plan);
    }
  }

  Future<void> syncPackagesToFirebase(
    List<Map<String, dynamic>> packages,
  ) async {
    for (var package in packages) {
      await _db.child('packages/${package['id']}').set(package);
    }
  }

  // ---------- REAL-TIME LISTENERS ----------
  Stream<DatabaseEvent> watchDietPlans() {
    return _db.child('diet_plans').onValue;
  }

  Stream<DatabaseEvent> watchPackages() {
    return _db.child('packages').onValue;
  }

  Stream<DatabaseEvent> watchUser(String userId) {
    return _db.child('users/$userId').onValue;
  }
}
