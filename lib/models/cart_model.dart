import 'package:cloud_firestore/cloud_firestore.dart';
import 'product_model.dart';

class CartItem {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final ProductSize? size;
  final ProductColor? color;
  final int quantity;
  final DateTime addedAt;
  final String sellerId;

  CartItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    this.size,
    this.color,
    required this.quantity,
    required this.addedAt,
    required this.sellerId,
  });

  factory CartItem.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return CartItem(
      id: doc.id,
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      productImage: data['productImage'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      size: data['size'] != null ? ProductSize.values[data['size']] : null,
      color: data['color'] != null ? ProductColor.values[data['color']] : null,
      quantity: data['quantity'] ?? 1,
      addedAt: (data['addedAt'] as Timestamp).toDate(),
      sellerId: data['sellerId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'size': size?.index,
      'color': color?.index,
      'quantity': quantity,
      'addedAt': Timestamp.fromDate(addedAt),
      'sellerId': sellerId,
    };
  }

  CartItem copyWith({
    String? id,
    String? productId,
    String? productName,
    String? productImage,
    double? price,
    ProductSize? size,
    ProductColor? color,
    int? quantity,
    DateTime? addedAt,
    String? sellerId,
  }) {
    return CartItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productImage: productImage ?? this.productImage,
      price: price ?? this.price,
      size: size ?? this.size,
      color: color ?? this.color,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
      sellerId: sellerId ?? this.sellerId,
    );
  }

  double get totalPrice => price * quantity;

  @override
  String toString() {
    return 'CartItem(id: $id, productId: $productId, productName: $productName, quantity: $quantity, price: $price, totalPrice: $totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.productId == productId &&
        other.size == size &&
        other.color == color;
  }

  @override
  int get hashCode {
    return Object.hash(productId, size, color);
  }
}

class CartModel {
  final String userId;
  final List<CartItem> items;
  final DateTime updatedAt;

  CartModel({
    required this.userId,
    this.items = const [],
    required this.updatedAt,
  });

  factory CartModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return CartModel(
      userId: doc.id,
      items:
          (data['items'] as List<dynamic>?)
              ?.map((e) => CartItemExtension.fromMap(e))
              .toList() ??
          [],
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'items': items.map((e) => e.toMap()).toList(),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  CartModel copyWith({
    String? userId,
    List<CartItem>? items,
    DateTime? updatedAt,
  }) {
    return CartModel(
      userId: userId ?? this.userId,
      items: items ?? this.items,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  int get totalItems => items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      items.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => items.isEmpty;

  // Group items by seller
  Map<String, List<CartItem>> get itemsBySeller {
    Map<String, List<CartItem>> grouped = {};
    for (var item in items) {
      if (grouped.containsKey(item.sellerId)) {
        grouped[item.sellerId]!.add(item);
      } else {
        grouped[item.sellerId] = [item];
      }
    }
    return grouped;
  }

  @override
  String toString() {
    return 'CartModel(userId: $userId, totalItems: $totalItems, totalPrice: $totalPrice, items: ${items.length})';
  }
}

// Extension method for CartItem to work with maps
extension CartItemExtension on CartItem {
  static CartItem fromMap(Map<String, dynamic> data) {
    return CartItem(
      id: data['id'] ?? '',
      productId: data['productId'] ?? '',
      productName: data['productName'] ?? '',
      productImage: data['productImage'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      size: data['size'] != null ? ProductSize.values[data['size']] : null,
      color: data['color'] != null ? ProductColor.values[data['color']] : null,
      quantity: data['quantity'] ?? 1,
      addedAt: (data['addedAt'] as Timestamp).toDate(),
      sellerId: data['sellerId'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'size': size?.index,
      'color': color?.index,
      'quantity': quantity,
      'addedAt': Timestamp.fromDate(addedAt),
      'sellerId': sellerId,
    };
  }
}
