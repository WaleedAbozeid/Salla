import 'package:flutter/foundation.dart';
import 'package:salla/models/cart_model.dart';
import 'package:salla/services/cart_service.dart';

class CartProvider with ChangeNotifier {
  final CartService _cartService = CartService();

  CartModel? _cart;
  bool _isLoading = false;
  String? _error;

  // Getters
  CartModel? get cart => _cart;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isEmpty => _cart?.isEmpty ?? true;
  int get totalItems => _cart?.totalItems ?? 0;
  double get totalPrice => _cart?.totalPrice ?? 0.0;

  // Initialize cart for user
  Future<void> initializeCart(String userId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await _cartService.getUserCart(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Load cart (alias for initializeCart)
  Future<void> loadCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // This will be called without userId for demo purposes
      // In real app, you'd get userId from AuthProvider
      _cart = CartModel(
        userId: 'demo_user',
        items: [],
        updatedAt: DateTime.now(),
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Add item to cart
  Future<bool> addToCart(CartItem item) async {
    if (_cart == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.addToCart(_cart!.userId, item);
      await refreshCart(); // Refresh cart after adding item
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update cart item quantity
  Future<bool> updateItemQuantity(String itemId, int quantity) async {
    if (_cart == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.updateCartItemQuantity(
        _cart!.userId,
        itemId,
        quantity,
      );
      await refreshCart(); // Refresh cart after updating
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update quantity (alias for updateItemQuantity)
  void updateQuantity(String itemId, int quantity) {
    if (_cart == null) return;

    final itemIndex = _cart!.items.indexWhere((item) => item.id == itemId);
    if (itemIndex != -1) {
      final updatedItem = _cart!.items[itemIndex].copyWith(quantity: quantity);
      _cart!.items[itemIndex] = updatedItem;
      notifyListeners();
    }
  }

  // Remove item from cart
  Future<bool> removeFromCart(String itemId) async {
    if (_cart == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.removeFromCart(_cart!.userId, itemId);
      await refreshCart(); // Refresh cart after removing item
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear cart
  Future<bool> clearCart() async {
    if (_cart == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.clearCart(_cart!.userId);
      await refreshCart(); // Refresh cart after clearing
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Refresh cart data
  Future<void> refreshCart() async {
    if (_cart == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await _cartService.getUserCart(_cart!.userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get cart item count
  Future<int> getCartItemCount() async {
    if (_cart == null) return 0;

    try {
      return await _cartService.getCartItemCount(_cart!.userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return 0;
    }
  }

  // Check if product is in cart
  Future<bool> isProductInCart(String productId) async {
    if (_cart == null) return false;

    try {
      return await _cartService.isProductInCart(_cart!.userId, productId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Get cart items by seller
  Future<Map<String, List<CartItem>>> getCartItemsBySeller() async {
    if (_cart == null) return {};

    try {
      return await _cartService.getCartItemsBySeller(_cart!.userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // Update cart item
  Future<bool> updateCartItem(CartItem updatedItem) async {
    if (_cart == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.updateCartItem(_cart!.userId, updatedItem);
      await refreshCart(); // Refresh cart after updating
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Merge guest cart with user cart
  Future<bool> mergeGuestCart(List<CartItem> guestCartItems) async {
    if (_cart == null) return false;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _cartService.mergeGuestCart(_cart!.userId, guestCartItems);
      await refreshCart(); // Refresh cart after merging
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Save guest cart (for non-authenticated users)
  Future<void> saveGuestCart(List<CartItem> items) async {
    try {
      await _cartService.saveGuestCart(items);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  // Get guest cart (for non-authenticated users)
  Future<List<CartItem>> getGuestCart() async {
    try {
      return await _cartService.getGuestCart();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return [];
    }
  }

  // Validate cart items
  Future<Map<String, bool>> validateCartItems() async {
    if (_cart == null) return {};

    try {
      return await _cartService.validateCartItems(_cart!.userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // Calculate cart totals
  Future<Map<String, double>> calculateCartTotals() async {
    if (_cart == null) return {};

    try {
      return await _cartService.calculateCartTotals(_cart!.userId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return {};
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Reset cart
  void resetCart() {
    _cart = null;
    _error = null;
    _isLoading = false;
    notifyListeners();
  }

  // Get cart item by product ID
  CartItem? getCartItemByProductId(String productId) {
    if (_cart == null) return null;

    try {
      return _cart!.items.firstWhere((item) => item.productId == productId);
    } catch (e) {
      return null;
    }
  }

  // Get cart items count by seller
  Map<String, int> getItemsCountBySeller() {
    if (_cart == null) return {};

    Map<String, int> counts = {};
    for (var item in _cart!.items) {
      counts[item.sellerId] = (counts[item.sellerId] ?? 0) + item.quantity;
    }
    return counts;
  }

  // Get total price by seller
  Map<String, double> getTotalPriceBySeller() {
    if (_cart == null) return {};

    Map<String, double> totals = {};
    for (var item in _cart!.items) {
      totals[item.sellerId] = (totals[item.sellerId] ?? 0.0) + item.totalPrice;
    }
    return totals;
  }
}
