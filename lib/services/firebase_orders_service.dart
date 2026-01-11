import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

/// Firebase Orders Service
///
/// Manages order/checkout data in Firebase Realtime Database
///
/// Addresses lecturer feedback:
/// - "All order details must be recorded in database"
/// - "Should be able to access them when needed from database to app"
/// - "Get all details from database, not hardcoded"
///
/// Database Structure:
/// orders/{orderId}
///   - userId: string
///   - userName: string
///   - userEmail: string
///   - userPhone: string
///   - deliveryAddress: string
///   - location: string (GPS coordinates)
///   - items: List<Map> (cart items)
///   - totalAmount: double
///   - paymentMethod: string
///   - orderStatus: string (pending, confirmed, delivered, cancelled)
///   - createdAt: timestamp
///   - updatedAt: timestamp
class FirebaseOrdersService {
  final DatabaseReference _ordersRef = FirebaseDatabase.instance.ref('orders');
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  /// Create a new order in Firebase Database
  Future<String> createOrder({
    required List<Map<String, dynamic>> cartItems,
    required double totalAmount,
    required String deliveryAddress,
    String? location,
    String? phone,
    String paymentMethod = 'Cash on Delivery',
  }) async {
    if (_currentUser == null) {
      throw Exception('User must be logged in to create an order');
    }

    try {
      // Generate unique order ID
      final orderId = _ordersRef.push().key!;
      final timestamp = DateTime.now().toIso8601String();

      // Prepare order data
      final orderData = {
        'orderId': orderId,
        'userId': _currentUser.uid,
        'userName': _currentUser.displayName ?? 'User',
        'userEmail': _currentUser.email ?? '',
        'userPhone': phone ?? '',
        'deliveryAddress': deliveryAddress,
        'location': location,
        'items': cartItems,
        'totalAmount': totalAmount,
        'paymentMethod': paymentMethod,
        'orderStatus': 'pending',
        'createdAt': timestamp,
        'updatedAt': timestamp,
      };

      // Save to Firebase Database
      await _ordersRef.child(orderId).set(orderData);

      print('Orders: Created order $orderId for user ${_currentUser.email}');
      print('Orders: Total amount: LKR $totalAmount');
      print('Orders: Items count: ${cartItems.length}');
      print('Orders: Delivery address: $deliveryAddress');

      return orderId;
    } catch (e) {
      print('Orders: Error creating order - $e');
      rethrow;
    }
  }

  /// Get all orders for current user
  Future<List<Map<String, dynamic>>> getUserOrders() async {
    if (_currentUser == null) {
      return [];
    }

    try {
      // Get all orders and filter client-side (more reliable than Firebase indexing)
      final snapshot = await _ordersRef.get().timeout(
        const Duration(seconds: 10),
        onTimeout:
            () =>
                throw Exception(
                  'Failed to load orders - check your connection',
                ),
      );

      if (!snapshot.exists) {
        return [];
      }

      final ordersData = snapshot.value;
      final ordersMap = ordersData as Map<dynamic, dynamic>;

      final allOrders = <Map<String, dynamic>>[];
      ordersMap.forEach((key, value) {
        if (value != null && value is Map) {
          final order = Map<String, dynamic>.from(value);
          allOrders.add(order);
        }
      });

      final userOrders =
          allOrders
              .where((order) => order['userId'] == _currentUser.uid)
              .toList();

      if (userOrders.isNotEmpty) {
        userOrders.sort((a, b) {
          final aDate = DateTime.parse(a['createdAt'] as String);
          final bDate = DateTime.parse(b['createdAt'] as String);
          return bDate.compareTo(aDate);
        });
      }

      return userOrders;
    } catch (e) {
      return [];
    }
  }

  /// Watch user orders with real-time updates
  Stream<List<Map<String, dynamic>>> watchUserOrders() {
    if (_currentUser == null) {
      return Stream.value([]);
    }

    print(
      '📡 Orders: Setting up real-time listener for user ${_currentUser.email}...',
    );

    return _ordersRef
        .orderByChild('userId')
        .equalTo(_currentUser.uid)
        .onValue
        .map((event) {
          if (!event.snapshot.exists) {
            print('Orders: No orders found (real-time)');
            return <Map<String, dynamic>>[];
          }

          final ordersMap = event.snapshot.value as Map<dynamic, dynamic>;
          final orders =
              ordersMap.values
                  .map((order) => Map<String, dynamic>.from(order as Map))
                  .toList();

          // Sort by creation date (newest first)
          orders.sort((a, b) {
            final aDate = DateTime.parse(a['createdAt'] as String);
            final bDate = DateTime.parse(b['createdAt'] as String);
            return bDate.compareTo(aDate);
          });

          print('Orders: Real-time update - ${orders.length} orders');
          return orders;
        });
  }

  /// Get a specific order by ID
  Future<Map<String, dynamic>?> getOrder(String orderId) async {
    try {
      final snapshot = await _ordersRef.child(orderId).get();

      if (!snapshot.exists) {
        print('! Orders: Order $orderId not found');
        return null;
      }

      print('Orders: Loaded order $orderId');
      return Map<String, dynamic>.from(snapshot.value as Map);
    } catch (e) {
      print('Orders: Error loading order $orderId - $e');
      return null;
    }
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      await _ordersRef.child(orderId).update({
        'orderStatus': newStatus,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      print('Orders: Updated order $orderId status to $newStatus');
    } catch (e) {
      print('Orders: Error updating order status - $e');
      rethrow;
    }
  }

  /// Cancel an order
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, 'cancelled');
  }

  /// Get all orders (admin function)
  Future<List<Map<String, dynamic>>> getAllOrders() async {
    try {
      final snapshot = await _ordersRef.get();

      if (!snapshot.exists) {
        print('Orders: No orders found in database');
        return [];
      }

      final ordersMap = snapshot.value as Map<dynamic, dynamic>;
      final orders =
          ordersMap.values
              .map((order) => Map<String, dynamic>.from(order as Map))
              .toList();

      // Sort by creation date (newest first)
      orders.sort((a, b) {
        final aDate = DateTime.parse(a['createdAt'] as String);
        final bDate = DateTime.parse(b['createdAt'] as String);
        return bDate.compareTo(aDate);
      });

      print('Orders: Loaded ${orders.length} total orders from database');
      return orders;
    } catch (e) {
      print('Orders: Error loading all orders - $e');
      return [];
    }
  }

  /// Get order statistics
  Future<Map<String, dynamic>> getOrderStats() async {
    if (_currentUser == null) {
      return {
        'totalOrders': 0,
        'pendingOrders': 0,
        'confirmedOrders': 0,
        'deliveredOrders': 0,
        'cancelledOrders': 0,
        'totalSpent': 0.0,
      };
    }

    try {
      final orders = await getUserOrders();

      final stats = {
        'totalOrders': orders.length,
        'pendingOrders':
            orders.where((o) => o['orderStatus'] == 'pending').length,
        'confirmedOrders':
            orders.where((o) => o['orderStatus'] == 'confirmed').length,
        'deliveredOrders':
            orders.where((o) => o['orderStatus'] == 'delivered').length,
        'cancelledOrders':
            orders.where((o) => o['orderStatus'] == 'cancelled').length,
        'totalSpent': orders.fold<double>(
          0.0,
          (sum, order) => sum + (order['totalAmount'] as num).toDouble(),
        ),
      };

      print(
        '📊 Orders: Statistics - ${stats['totalOrders']} total orders, LKR ${stats['totalSpent']} spent',
      );
      return stats;
    } catch (e) {
      print('Orders: Error calculating statistics - $e');
      return {
        'totalOrders': 0,
        'pendingOrders': 0,
        'confirmedOrders': 0,
        'deliveredOrders': 0,
        'cancelledOrders': 0,
        'totalSpent': 0.0,
      };
    }
  }
}
