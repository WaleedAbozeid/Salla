import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:salla/models/cart_model.dart';

class CartService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user cart
  Future<CartModel> getUserCart(String userId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection('carts')
          .doc(userId)
          .get();
      if (doc.exists) {
        return CartModel.fromFirestore(doc);
      } else {
        // Create empty cart if it doesn't exist
        CartModel emptyCart = CartModel(
          userId: userId,
          items: [],
          updatedAt: DateTime.now(),
        );
        await _firestore
            .collection('carts')
            .doc(userId)
            .set(emptyCart.toFirestore());
        return emptyCart;
      }
    } catch (e) {
      throw Exception('Failed to fetch cart: $e');
    }
  }

  // Add item to cart
  Future<void> addToCart(String userId, CartItem item) async {
    try {
      CartModel cart = await getUserCart(userId);

      // Check if item already exists in cart
      int existingIndex = cart.items.indexWhere(
        (cartItem) =>
            cartItem.productId == item.productId &&
            cartItem.size == item.size &&
            cartItem.color == item.color,
      );

      if (existingIndex != -1) {
        // Update quantity of existing item
        CartItem existingItem = cart.items[existingIndex];
        CartItem updatedItem = existingItem.copyWith(
          quantity: existingItem.quantity + item.quantity,
        );

        cart.items[existingIndex] = updatedItem;
      } else {
        // Add new item to cart
        cart.items.add(item);
      }

      await _firestore.collection('carts').doc(userId).update({
        'items': cart.items.map((e) => e.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to add item to cart: $e');
    }
  }

  // Update cart item quantity
  Future<void> updateCartItemQuantity(
    String userId,
    String itemId,
    int quantity,
  ) async {
    try {
      if (quantity <= 0) {
        await removeFromCart(userId, itemId);
        return;
      }

      CartModel cart = await getUserCart(userId);
      int itemIndex = cart.items.indexWhere((item) => item.id == itemId);

      if (itemIndex != -1) {
        CartItem updatedItem = cart.items[itemIndex].copyWith(
          quantity: quantity,
        );
        cart.items[itemIndex] = updatedItem;

        await _firestore.collection('carts').doc(userId).update({
          'items': cart.items.map((e) => e.toMap()).toList(),
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      throw Exception('Failed to update cart item quantity: $e');
    }
  }

  // Remove item from cart
  Future<void> removeFromCart(String userId, String itemId) async {
    try {
      CartModel cart = await getUserCart(userId);
      cart.items.removeWhere((item) => item.id == itemId);

      await _firestore.collection('carts').doc(userId).update({
        'items': cart.items.map((e) => e.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to remove item from cart: $e');
    }
  }

  // Clear cart
  Future<void> clearCart(String userId) async {
    try {
      await _firestore.collection('carts').doc(userId).update({
        'items': [],
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to clear cart: $e');
    }
  }

  // Get cart item count
  Future<int> getCartItemCount(String userId) async {
    try {
      CartModel cart = await getUserCart(userId);
      return cart.totalItems;
    } catch (e) {
      return 0;
    }
  }

  // Check if product is in cart
  Future<bool> isProductInCart(String userId, String productId) async {
    try {
      CartModel cart = await getUserCart(userId);
      return cart.items.any((item) => item.productId == productId);
    } catch (e) {
      return false;
    }
  }

  // Get cart items by seller
  Future<Map<String, List<CartItem>>> getCartItemsBySeller(
    String userId,
  ) async {
    try {
      CartModel cart = await getUserCart(userId);
      return cart.itemsBySeller;
    } catch (e) {
      throw Exception('Failed to get cart items by seller: $e');
    }
  }

  // Update cart item
  Future<void> updateCartItem(String userId, CartItem updatedItem) async {
    try {
      CartModel cart = await getUserCart(userId);
      int itemIndex = cart.items.indexWhere(
        (item) => item.id == updatedItem.id,
      );

      if (itemIndex != -1) {
        cart.items[itemIndex] = updatedItem;

        await _firestore.collection('carts').doc(userId).update({
          'items': cart.items.map((e) => e.toMap()).toList(),
          'updatedAt': Timestamp.fromDate(DateTime.now()),
        });
      }
    } catch (e) {
      throw Exception('Failed to update cart item: $e');
    }
  }

  // Merge guest cart with user cart
  Future<void> mergeGuestCart(
    String userId,
    List<CartItem> guestCartItems,
  ) async {
    try {
      CartModel userCart = await getUserCart(userId);

      for (CartItem guestItem in guestCartItems) {
        int existingIndex = userCart.items.indexWhere(
          (cartItem) =>
              cartItem.productId == guestItem.productId &&
              cartItem.size == guestItem.size &&
              cartItem.color == guestItem.color,
        );

        if (existingIndex != -1) {
          // Update quantity of existing item
          CartItem existingItem = userCart.items[existingIndex];
          CartItem updatedItem = existingItem.copyWith(
            quantity: existingItem.quantity + guestItem.quantity,
          );
          userCart.items[existingIndex] = updatedItem;
        } else {
          // Add guest item to user cart
          userCart.items.add(guestItem);
        }
      }

      await _firestore.collection('carts').doc(userId).update({
        'items': userCart.items.map((e) => e.toMap()).toList(),
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to merge guest cart: $e');
    }
  }

  // Save cart for guest user (local storage)
  Future<void> saveGuestCart(List<CartItem> items) async {
    try {
      // This would typically use SharedPreferences or local database
      // For now, we'll just log the operation
      print('Saving guest cart with ${items.length} items');
    } catch (e) {
      throw Exception('Failed to save guest cart: $e');
    }
  }

  // Get guest cart (local storage)
  Future<List<CartItem>> getGuestCart() async {
    try {
      // This would typically retrieve from SharedPreferences or local database
      // For now, returning empty list
      return [];
    } catch (e) {
      throw Exception('Failed to get guest cart: $e');
    }
  }

  // Validate cart items (check stock availability)
  Future<Map<String, bool>> validateCartItems(String userId) async {
    try {
      CartModel cart = await getUserCart(userId);
      Map<String, bool> validationResults = {};

      for (CartItem item in cart.items) {
        // This would check actual product stock from database
        // For now, assuming all items are valid
        validationResults[item.id] = true;
      }

      return validationResults;
    } catch (e) {
      throw Exception('Failed to validate cart items: $e');
    }
  }

  // Calculate cart totals
  Future<Map<String, double>> calculateCartTotals(String userId) async {
    try {
      CartModel cart = await getUserCart(userId);
      Map<String, double> totals = {
        'subtotal': cart.totalPrice,
        'shipping': 0.0, // This would be calculated based on shipping rules
        'tax': 0.0, // This would be calculated based on tax rules
        'discount': 0.0, // This would be calculated based on coupons
        'total': cart.totalPrice, // This would include all calculations
      };

      return totals;
    } catch (e) {
      throw Exception('Failed to calculate cart totals: $e');
    }
  }
}
