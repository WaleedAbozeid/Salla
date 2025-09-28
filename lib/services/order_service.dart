import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:salla/models/order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create new order
  Future<String> createOrder(OrderModel order) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('orders')
          .add(order.toFirestore());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create order: $e');
    }
  }

  // Get user orders
  Future<List<OrderModel>> getUserOrders(
    String userId, {
    int limit = 20,
  }) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch user orders: $e');
    }
  }

  // Get order by ID
  Future<OrderModel?> getOrderById(String orderId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('orders')
          .doc(orderId)
          .get();
      if (doc.exists) {
        return OrderModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to fetch order: $e');
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      DateTime now = DateTime.now();
      Map<String, dynamic> updateData = {
        'status': status.index,
        'updatedAt': Timestamp.fromDate(now),
      };

      // Add specific timestamps based on status
      switch (status) {
        case OrderStatus.shipped:
          updateData['shippedDate'] = Timestamp.fromDate(now);
          break;
        case OrderStatus.delivered:
          updateData['deliveredDate'] = Timestamp.fromDate(now);
          break;
        default:
          break;
      }

      await _firestore.collection('orders').doc(orderId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update order status: $e');
    }
  }

  // Update payment status
  Future<void> updatePaymentStatus(String orderId, PaymentStatus status) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'paymentStatus': status.index,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'status': OrderStatus.cancelled.index,
        'metadata.cancellationReason': reason,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to cancel order: $e');
    }
  }

  // Get orders by status
  Future<List<OrderModel>> getOrdersByStatus(
    String userId,
    OrderStatus status, {
    int limit = 20,
  }) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: status.index)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch orders by status: $e');
    }
  }

  // Get pending orders (for admin)
  Future<List<OrderModel>> getPendingOrders({int limit = 50}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('status', isEqualTo: OrderStatus.pending.index)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch pending orders: $e');
    }
  }

  // Get processing orders (for admin)
  Future<List<OrderModel>> getProcessingOrders({int limit = 50}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('status', isEqualTo: OrderStatus.processing.index)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch processing orders: $e');
    }
  }

  // Get shipped orders (for admin)
  Future<List<OrderModel>> getShippedOrders({int limit = 50}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('status', isEqualTo: OrderStatus.shipped.index)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch shipped orders: $e');
    }
  }

  // Get delivered orders (for admin)
  Future<List<OrderModel>> getDeliveredOrders({int limit = 50}) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('status', isEqualTo: OrderStatus.delivered.index)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch delivered orders: $e');
    }
  }

  // Get order statistics
  Future<Map<String, int>> getOrderStatistics(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .get();

      Map<String, int> statistics = {
        'total': 0,
        'pending': 0,
        'processing': 0,
        'shipped': 0,
        'delivered': 0,
        'cancelled': 0,
      };

      for (var doc in snapshot.docs) {
        OrderModel order = OrderModel.fromFirestore(doc);
        statistics['total'] = (statistics['total'] ?? 0) + 1;

        switch (order.status) {
          case OrderStatus.pending:
            statistics['pending'] = (statistics['pending'] ?? 0) + 1;
            break;
          case OrderStatus.processing:
            statistics['processing'] = (statistics['processing'] ?? 0) + 1;
            break;
          case OrderStatus.shipped:
            statistics['shipped'] = (statistics['shipped'] ?? 0) + 1;
            break;
          case OrderStatus.delivered:
            statistics['delivered'] = (statistics['delivered'] ?? 0) + 1;
            break;
          case OrderStatus.cancelled:
            statistics['cancelled'] = (statistics['cancelled'] ?? 0) + 1;
            break;
          default:
            break;
        }
      }

      return statistics;
    } catch (e) {
      throw Exception('Failed to get order statistics: $e');
    }
  }

  // Get recent orders
  Future<List<OrderModel>> getRecentOrders(
    String userId, {
    int limit = 10,
  }) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('orderDate', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch recent orders: $e');
    }
  }

  // Update tracking information
  Future<void> updateTrackingInfo(String orderId, String trackingNumber) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'trackingNumber': trackingNumber,
        'status': OrderStatus.shipped.index,
        'shippedDate': Timestamp.fromDate(DateTime.now()),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update tracking information: $e');
    }
  }

  // Add order note
  Future<void> addOrderNote(String orderId, String note) async {
    try {
      await _firestore.collection('orders').doc(orderId).update({
        'notes': note,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to add order note: $e');
    }
  }

  // Get orders by date range
  Future<List<OrderModel>> getOrdersByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where(
            'orderDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate),
          )
          .where('orderDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .orderBy('orderDate', descending: true)
          .get();

      return snapshot.docs.map((doc) => OrderModel.fromFirestore(doc)).toList();
    } catch (e) {
      throw Exception('Failed to fetch orders by date range: $e');
    }
  }

  // Get total spent by user
  Future<double> getTotalSpent(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: OrderStatus.delivered.index)
          .get();

      double total = 0.0;
      for (var doc in snapshot.docs) {
        OrderModel order = OrderModel.fromFirestore(doc);
        total += order.total;
      }

      return total;
    } catch (e) {
      throw Exception('Failed to calculate total spent: $e');
    }
  }
}
