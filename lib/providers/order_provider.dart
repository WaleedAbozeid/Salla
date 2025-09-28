import 'package:flutter/foundation.dart';
import 'package:salla/models/order_model.dart';
import 'package:salla/services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();

  List<OrderModel> _orders = [];
  List<OrderModel> _pendingOrders = [];
  List<OrderModel> _processingOrders = [];
  List<OrderModel> _shippedOrders = [];
  List<OrderModel> _deliveredOrders = [];
  OrderModel? _selectedOrder;
  bool _isLoading = false;
  bool _isLoadingPending = false;
  bool _isLoadingProcessing = false;
  bool _isLoadingShipped = false;
  bool _isLoadingDelivered = false;
  String? _error;

  // Getters
  List<OrderModel> get orders => _orders;
  List<OrderModel> get pendingOrders => _pendingOrders;
  List<OrderModel> get processingOrders => _processingOrders;
  List<OrderModel> get shippedOrders => _shippedOrders;
  List<OrderModel> get deliveredOrders => _deliveredOrders;
  OrderModel? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  bool get isLoadingPending => _isLoadingPending;
  bool get isLoadingProcessing => _isLoadingProcessing;
  bool get isLoadingShipped => _isLoadingShipped;
  bool get isLoadingDelivered => _isLoadingDelivered;
  String? get error => _error;

  // Create new order
  Future<String?> createOrder(OrderModel order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String orderId = await _orderService.createOrder(order);
      _isLoading = false;
      notifyListeners();
      return orderId;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  // Get user orders
  Future<void> getUserOrders(String userId, {int limit = 20}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getUserOrders(userId, limit: limit);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get order by ID
  Future<void> getOrderById(String orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedOrder = await _orderService.getOrderById(orderId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update order status
  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.updateOrderStatus(orderId, status);
      // Refresh orders after status update
      if (_selectedOrder?.id == orderId) {
        await getOrderById(orderId);
      }
      await getUserOrders(_selectedOrder?.userId ?? '');
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update payment status
  Future<bool> updatePaymentStatus(String orderId, PaymentStatus status) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.updatePaymentStatus(orderId, status);
      // Refresh order after payment status update
      if (_selectedOrder?.id == orderId) {
        await getOrderById(orderId);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Cancel order
  Future<bool> cancelOrder(String orderId, String reason) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.cancelOrder(orderId, reason);
      // Refresh orders after cancellation
      if (_selectedOrder?.id == orderId) {
        await getOrderById(orderId);
      }
      await getUserOrders(_selectedOrder?.userId ?? '');
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get orders by status
  Future<void> getOrdersByStatus(
    String userId,
    OrderStatus status, {
    int limit = 20,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      List<OrderModel> ordersByStatus = await _orderService.getOrdersByStatus(
        userId,
        status,
        limit: limit,
      );

      // Update the appropriate list based on status
      switch (status) {
        case OrderStatus.pending:
          _pendingOrders = ordersByStatus;
          break;
        case OrderStatus.processing:
          _processingOrders = ordersByStatus;
          break;
        case OrderStatus.shipped:
          _shippedOrders = ordersByStatus;
          break;
        case OrderStatus.delivered:
          _deliveredOrders = ordersByStatus;
          break;
        default:
          break;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get pending orders (admin)
  Future<void> getPendingOrders({int limit = 50}) async {
    _isLoadingPending = true;
    _error = null;
    notifyListeners();

    try {
      _pendingOrders = await _orderService.getPendingOrders(limit: limit);
      _isLoadingPending = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingPending = false;
      notifyListeners();
    }
  }

  // Get processing orders (admin)
  Future<void> getProcessingOrders({int limit = 50}) async {
    _isLoadingProcessing = true;
    _error = null;
    notifyListeners();

    try {
      _processingOrders = await _orderService.getProcessingOrders(limit: limit);
      _isLoadingProcessing = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingProcessing = false;
      notifyListeners();
    }
  }

  // Get shipped orders (admin)
  Future<void> getShippedOrders({int limit = 50}) async {
    _isLoadingShipped = true;
    _error = null;
    notifyListeners();

    try {
      _shippedOrders = await _orderService.getShippedOrders(limit: limit);
      _isLoadingShipped = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingShipped = false;
      notifyListeners();
    }
  }

  // Get delivered orders (admin)
  Future<void> getDeliveredOrders({int limit = 50}) async {
    _isLoadingDelivered = true;
    _error = null;
    notifyListeners();

    try {
      _deliveredOrders = await _orderService.getDeliveredOrders(limit: limit);
      _isLoadingDelivered = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoadingDelivered = false;
      notifyListeners();
    }
  }

  // Get order statistics
  Future<Map<String, int>> getOrderStatistics(String userId) async {
    try {
      return await _orderService.getOrderStatistics(userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // Get recent orders
  Future<void> getRecentOrders(String userId, {int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getRecentOrders(userId, limit: limit);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update tracking information
  Future<bool> updateTrackingInfo(String orderId, String trackingNumber) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.updateTrackingInfo(orderId, trackingNumber);
      // Refresh order after updating tracking info
      if (_selectedOrder?.id == orderId) {
        await getOrderById(orderId);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Add order note
  Future<bool> addOrderNote(String orderId, String note) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.addOrderNote(orderId, note);
      // Refresh order after adding note
      if (_selectedOrder?.id == orderId) {
        await getOrderById(orderId);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Get orders by date range
  Future<void> getOrdersByDateRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getOrdersByDateRange(
        userId,
        startDate,
        endDate,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get total spent by user
  Future<double> getTotalSpent(String userId) async {
    try {
      return await _orderService.getTotalSpent(userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0.0;
    }
  }

  // Clear selected order
  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }

  // Clear all orders
  void clearOrders() {
    _orders = [];
    _pendingOrders = [];
    _processingOrders = [];
    _shippedOrders = [];
    _deliveredOrders = [];
    _selectedOrder = null;
    _error = null;
    notifyListeners();
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Refresh all data
  Future<void> refreshAllData() async {
    if (_selectedOrder != null) {
      await getUserOrders(_selectedOrder!.userId);
      await getOrderById(_selectedOrder!.id);
    }
  }

  // Set selected order
  void setSelectedOrder(OrderModel order) {
    _selectedOrder = order;
    notifyListeners();
  }

  // Get orders count by status
  Map<OrderStatus, int> getOrdersCountByStatus() {
    Map<OrderStatus, int> counts = {};
    for (var order in _orders) {
      counts[order.status] = (counts[order.status] ?? 0) + 1;
    }
    return counts;
  }

  // Get total order value
  double getTotalOrderValue() {
    return _orders.fold(0.0, (sum, order) => sum + order.total);
  }

  // Get average order value
  double getAverageOrderValue() {
    if (_orders.isEmpty) return 0.0;
    return getTotalOrderValue() / _orders.length;
  }
}
