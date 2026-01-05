import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Firebase Cart Service - Demonstrates CRUD Operations
///
/// This service implements all CRUD operations for the cart:
/// - CREATE: Add items to cart → saved to Firebase
/// - READ: Load cart items from Firebase
/// - UPDATE: Change item quantity → updated in Firebase real-time
/// - DELETE: Remove items from cart → deleted from Firebase
///
/// All operations sync to Firebase Realtime Database instantly,
/// demonstrating backend integration for the MAD assignment.
class FirebaseCartService {
  // Firebase Realtime Database reference
  final DatabaseReference _db = FirebaseDatabase.instance.ref();

  /// Get current user ID from Firebase Auth
  /// Returns authenticated user's UID, or 'demo_user_001' if not authenticated
  String get _userId {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return user.uid;
    }
    // Fallback for development/testing
    return 'demo_user_001';
  }

  /// Get reference to user's cart in Firebase
  /// Path: /carts/{userId}/items/
  DatabaseReference get _cartRef => _db.child('carts/$_userId/items');

  // ============================================================================
  // CREATE - Add item to cart (Firebase CRUD Operation #1)
  // ============================================================================

  /// Adds a new item to the cart in Firebase.
  ///
  /// This demonstrates CREATE operation in CRUD.
  /// The item is immediately saved to Firebase Realtime Database.
  ///
  /// Parameters:
  /// - packageId: Unique identifier for the package
  /// - title: Package name
  /// - price: Package price (numeric value)
  /// - imageUrl: Package image URL
  /// - quantity: Initial quantity (default: 1)
  ///
  /// Returns the Firebase-generated cart item ID
  Future<String> addToCart({
    required int packageId,
    required String title,
    required double price,
    required String imageUrl,
    int quantity = 1,
  }) async {
    try {
      print('🛒 Firebase Cart: CREATE - Adding item to cart...');

      // Check if item already exists in cart
      final existingItem = await getCartItemByPackageId(packageId);

      if (existingItem != null) {
        // Item exists - update quantity instead
        print('🛒 Firebase Cart: Item exists, updating quantity...');
        final newQuantity = (existingItem['quantity'] as int) + quantity;
        await updateCartItemQuantity(
          existingItem['cartItemId'] as String,
          newQuantity,
        );
        return existingItem['cartItemId'] as String;
      }

      // Create new cart item
      final newItemRef = _cartRef.push(); // Generate unique ID
      final cartItemId = newItemRef.key!;

      final cartItemData = {
        'cartItemId': cartItemId,
        'packageId': packageId,
        'title': title,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'addedAt': ServerValue.timestamp,
        'updatedAt': ServerValue.timestamp,
      };

      // Save to Firebase (CREATE operation)
      await newItemRef.set(cartItemData);

      print(
        '🛒 Firebase Cart: CREATE SUCCESS - Item added with ID: $cartItemId',
      );
      return cartItemId;
    } catch (e) {
      print('🛒 Firebase Cart: CREATE ERROR - $e');
      rethrow;
    }
  }

  // ============================================================================
  // READ - Get all cart items (Firebase CRUD Operation #2)
  // ============================================================================

  /// Retrieves all items in the user's cart from Firebase.
  ///
  /// This demonstrates READ operation in CRUD.
  /// Returns a list of all cart items stored in Firebase.
  ///
  /// Returns List of cart item maps with all details
  Future<List<Map<String, dynamic>>> getCartItems() async {
    try {
      print('🛒 Firebase Cart: READ - Fetching all cart items...');

      final snapshot = await _cartRef.get();

      if (!snapshot.exists) {
        print('🛒 Firebase Cart: READ - No items in cart');
        return [];
      }

      // Convert Firebase snapshot to List
      final List<Map<String, dynamic>> cartItems = [];
      final data = snapshot.value as Map<dynamic, dynamic>;

      data.forEach((key, value) {
        final item = Map<String, dynamic>.from(value as Map);
        cartItems.add(item);
      });

      print('🛒 Firebase Cart: READ SUCCESS - Found ${cartItems.length} items');
      return cartItems;
    } catch (e) {
      print('🛒 Firebase Cart: READ ERROR - $e');
      return [];
    }
  }

  // ============================================================================
  // READ - Get cart item by package ID (Helper for checking duplicates)
  // ============================================================================

  /// Finds a cart item by its package ID.
  /// Used to check if an item already exists before adding.
  Future<Map<String, dynamic>?> getCartItemByPackageId(int packageId) async {
    try {
      final snapshot =
          await _cartRef.orderByChild('packageId').equalTo(packageId).get();

      if (!snapshot.exists) return null;

      final data = snapshot.value as Map<dynamic, dynamic>;
      final firstItem = data.values.first as Map;
      return Map<String, dynamic>.from(firstItem);
    } catch (e) {
      print('🛒 Firebase Cart: Error finding item - $e');
      return null;
    }
  }

  // ============================================================================
  // READ - Listen to cart changes in real-time (Demonstrates real-time sync)
  // ============================================================================

  /// Listens to cart changes in real-time from Firebase.
  ///
  /// This demonstrates Firebase's real-time capabilities.
  /// Any changes to the cart (add, update, delete) will trigger this stream.
  /// Perfect for showing live UI updates in the demo!
  ///
  /// Returns a Stream that emits cart items whenever they change
  Stream<List<Map<String, dynamic>>> watchCartItems() {
    print('🛒 Firebase Cart: Setting up real-time listener...');

    return _cartRef.onValue.map((event) {
      if (!event.snapshot.exists) {
        return <Map<String, dynamic>>[];
      }

      final data = event.snapshot.value as Map<dynamic, dynamic>;
      final List<Map<String, dynamic>> cartItems = [];

      data.forEach((key, value) {
        final item = Map<String, dynamic>.from(value as Map);
        cartItems.add(item);
      });

      print('🛒 Firebase Cart: Real-time update - ${cartItems.length} items');
      return cartItems;
    });
  }

  // ============================================================================
  // UPDATE - Change item quantity (Firebase CRUD Operation #3)
  // ============================================================================

  /// Updates the quantity of a cart item in Firebase.
  ///
  /// This demonstrates UPDATE operation in CRUD.
  /// Changes are immediately reflected in Firebase.
  ///
  /// Parameters:
  /// - cartItemId: The Firebase-generated cart item ID
  /// - newQuantity: The new quantity value
  Future<void> updateCartItemQuantity(
    String cartItemId,
    int newQuantity,
  ) async {
    try {
      print('🛒 Firebase Cart: UPDATE - Changing quantity to $newQuantity...');

      if (newQuantity <= 0) {
        // If quantity is 0 or less, remove item instead
        await removeFromCart(cartItemId);
        return;
      }

      // Update quantity in Firebase (UPDATE operation)
      await _cartRef.child(cartItemId).update({
        'quantity': newQuantity,
        'updatedAt': ServerValue.timestamp,
      });

      print('🛒 Firebase Cart: UPDATE SUCCESS - Quantity updated');
    } catch (e) {
      print('🛒 Firebase Cart: UPDATE ERROR - $e');
      rethrow;
    }
  }

  // ============================================================================
  // DELETE - Remove item from cart (Firebase CRUD Operation #4)
  // ============================================================================

  /// Removes an item from the cart in Firebase.
  ///
  /// This demonstrates DELETE operation in CRUD.
  /// The item is permanently removed from Firebase.
  ///
  /// Parameters:
  /// - cartItemId: The Firebase-generated cart item ID to remove
  Future<void> removeFromCart(String cartItemId) async {
    try {
      print('🛒 Firebase Cart: DELETE - Removing item $cartItemId...');

      // Delete from Firebase (DELETE operation)
      await _cartRef.child(cartItemId).remove();

      print('🛒 Firebase Cart: DELETE SUCCESS - Item removed');
    } catch (e) {
      print('🛒 Firebase Cart: DELETE ERROR - $e');
      rethrow;
    }
  }

  // ============================================================================
  // DELETE - Clear entire cart (Bulk delete operation)
  // ============================================================================

  /// Removes all items from the cart.
  /// Useful for "Clear Cart" functionality or after checkout.
  Future<void> clearCart() async {
    try {
      print('🛒 Firebase Cart: DELETE ALL - Clearing entire cart...');

      await _cartRef.remove();

      print('🛒 Firebase Cart: DELETE ALL SUCCESS - Cart cleared');
    } catch (e) {
      print('🛒 Firebase Cart: DELETE ALL ERROR - $e');
      rethrow;
    }
  }

  // ============================================================================
  // HELPER - Get cart summary (for display purposes)
  // ============================================================================

  /// Calculates cart totals and item count.
  /// Returns summary data for UI display.
  Future<Map<String, dynamic>> getCartSummary() async {
    try {
      final items = await getCartItems();

      int totalItems = 0;
      double totalPrice = 0.0;

      for (var item in items) {
        final quantity = item['quantity'] as int;
        final price = (item['price'] as num).toDouble();
        totalItems += quantity;
        totalPrice += (price * quantity);
      }

      return {
        'itemCount': items.length,
        'totalItems': totalItems,
        'totalPrice': totalPrice,
      };
    } catch (e) {
      print('🛒 Firebase Cart: Error calculating summary - $e');
      return {'itemCount': 0, 'totalItems': 0, 'totalPrice': 0.0};
    }
  }
}
