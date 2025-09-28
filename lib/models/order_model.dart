import 'package:cloud_firestore/cloud_firestore.dart';
import 'cart_model.dart';

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled,
  returned,
  refunded,
}

enum PaymentMethod {
  cashOnDelivery,
  creditCard,
  debitCard,
  paypal,
  applePay,
  googlePay,
  bankTransfer,
}

enum PaymentStatus { pending, paid, failed, refunded, cancelled }

class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String userEmail;
  final String userPhone;
  final AddressModel shippingAddress;
  final AddressModel? billingAddress;
  final List<CartItem> items;
  final OrderStatus status;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final double subtotal;
  final double shippingFee;
  final double tax;
  final double discount;
  final double total;
  final String? couponCode;
  final String? notes;
  final DateTime orderDate;
  final DateTime? shippedDate;
  final DateTime? deliveredDate;
  final DateTime updatedAt;
  final String trackingNumber;
  final Map<String, dynamic> metadata;

  OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userEmail,
    required this.userPhone,
    required this.shippingAddress,
    this.billingAddress,
    required this.items,
    required this.status,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.subtotal,
    this.shippingFee = 0.0,
    this.tax = 0.0,
    this.discount = 0.0,
    required this.total,
    this.couponCode,
    this.notes,
    required this.orderDate,
    this.shippedDate,
    this.deliveredDate,
    required this.updatedAt,
    this.trackingNumber = '',
    this.metadata = const {},
  });

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return OrderModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      userName: data['userName'] ?? '',
      userEmail: data['userEmail'] ?? '',
      userPhone: data['userPhone'] ?? '',
      shippingAddress: AddressModel.fromMap(data['shippingAddress'] ?? {}),
      billingAddress: data['billingAddress'] != null
          ? AddressModel.fromMap(data['billingAddress'])
          : null,
      items:
          (data['items'] as List<dynamic>?)
              ?.map((e) => CartItemExtension.fromMap(e))
              .toList() ??
          [],
      status: OrderStatus.values[data['status'] ?? 0],
      paymentMethod: PaymentMethod.values[data['paymentMethod'] ?? 0],
      paymentStatus: PaymentStatus.values[data['paymentStatus'] ?? 0],
      subtotal: (data['subtotal'] ?? 0.0).toDouble(),
      shippingFee: (data['shippingFee'] ?? 0.0).toDouble(),
      tax: (data['tax'] ?? 0.0).toDouble(),
      discount: (data['discount'] ?? 0.0).toDouble(),
      total: (data['total'] ?? 0.0).toDouble(),
      couponCode: data['couponCode'],
      notes: data['notes'],
      orderDate: (data['orderDate'] as Timestamp).toDate(),
      shippedDate: data['shippedDate'] != null
          ? (data['shippedDate'] as Timestamp).toDate()
          : null,
      deliveredDate: data['deliveredDate'] != null
          ? (data['deliveredDate'] as Timestamp).toDate()
          : null,
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      trackingNumber: data['trackingNumber'] ?? '',
      metadata: Map<String, dynamic>.from(data['metadata'] ?? {}),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'userName': userName,
      'userEmail': userEmail,
      'userPhone': userPhone,
      'shippingAddress': shippingAddress.toMap(),
      'billingAddress': billingAddress?.toMap(),
      'items': items.map((e) => e.toMap()).toList(),
      'status': status.index,
      'paymentMethod': paymentMethod.index,
      'paymentStatus': paymentStatus.index,
      'subtotal': subtotal,
      'shippingFee': shippingFee,
      'tax': tax,
      'discount': discount,
      'total': total,
      'couponCode': couponCode,
      'notes': notes,
      'orderDate': Timestamp.fromDate(orderDate),
      'shippedDate': shippedDate != null
          ? Timestamp.fromDate(shippedDate!)
          : null,
      'deliveredDate': deliveredDate != null
          ? Timestamp.fromDate(deliveredDate!)
          : null,
      'updatedAt': Timestamp.fromDate(updatedAt),
      'trackingNumber': trackingNumber,
      'metadata': metadata,
    };
  }

  OrderModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? userEmail,
    String? userPhone,
    AddressModel? shippingAddress,
    AddressModel? billingAddress,
    List<CartItem>? items,
    OrderStatus? status,
    PaymentMethod? paymentMethod,
    PaymentStatus? paymentStatus,
    double? subtotal,
    double? shippingFee,
    double? tax,
    double? discount,
    double? total,
    String? couponCode,
    String? notes,
    DateTime? orderDate,
    DateTime? shippedDate,
    DateTime? deliveredDate,
    DateTime? updatedAt,
    String? trackingNumber,
    Map<String, dynamic>? metadata,
  }) {
    return OrderModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userPhone: userPhone ?? this.userPhone,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      billingAddress: billingAddress ?? this.billingAddress,
      items: items ?? this.items,
      status: status ?? this.status,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      subtotal: subtotal ?? this.subtotal,
      shippingFee: shippingFee ?? this.shippingFee,
      tax: tax ?? this.tax,
      discount: discount ?? this.discount,
      total: total ?? this.total,
      couponCode: couponCode ?? this.couponCode,
      notes: notes ?? this.notes,
      orderDate: orderDate ?? this.orderDate,
      shippedDate: shippedDate ?? this.shippedDate,
      deliveredDate: deliveredDate ?? this.deliveredDate,
      updatedAt: updatedAt ?? this.updatedAt,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      metadata: metadata ?? this.metadata,
    );
  }

  bool get canCancel =>
      status == OrderStatus.pending || status == OrderStatus.confirmed;
  bool get canReturn => status == OrderStatus.delivered;
  bool get isCompleted => status == OrderStatus.delivered;
  bool get isPaid => paymentStatus == PaymentStatus.paid;
  bool get isShipped =>
      status == OrderStatus.shipped || status == OrderStatus.delivered;

  @override
  String toString() {
    return 'OrderModel(id: $id, userId: $userId, status: $status, total: $total, items: ${items.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is OrderModel && other.id == id;
  }

  @override
  int get hashCode {
    return id.hashCode;
  }
}

class AddressModel {
  final String street;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final String? apartment;
  final String? instructions;

  AddressModel({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
    this.apartment,
    this.instructions,
  });

  factory AddressModel.fromMap(Map<String, dynamic> data) {
    return AddressModel(
      street: data['street'] ?? '',
      city: data['city'] ?? '',
      state: data['state'] ?? '',
      country: data['country'] ?? '',
      zipCode: data['zipCode'] ?? '',
      apartment: data['apartment'],
      instructions: data['instructions'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'country': country,
      'zipCode': zipCode,
      'apartment': apartment,
      'instructions': instructions,
    };
  }

  String get fullAddress {
    String address = '$street, $city, $state $zipCode, $country';
    if (apartment != null && apartment!.isNotEmpty) {
      address = '$apartment, $address';
    }
    return address;
  }

  AddressModel copyWith({
    String? street,
    String? city,
    String? state,
    String? country,
    String? zipCode,
    String? apartment,
    String? instructions,
  }) {
    return AddressModel(
      street: street ?? this.street,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      zipCode: zipCode ?? this.zipCode,
      apartment: apartment ?? this.apartment,
      instructions: instructions ?? this.instructions,
    );
  }

  @override
  String toString() {
    return 'AddressModel(street: $street, city: $city, state: $state, country: $country, zipCode: $zipCode)';
  }
}
