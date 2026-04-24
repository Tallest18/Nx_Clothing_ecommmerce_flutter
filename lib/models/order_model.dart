class OrderModel {
  final String id;
  final String userId;
  final String userName;
  final String productId;
  final String productName;
  final String productImage;
  final double totalPrice;
  final int quantity;
  final String selectedColor;
  final String selectedSize;
  final String deliveryAddress;
  final String paymentMethod;
  final String status; // pending, processing, shipped, delivered, cancelled
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.totalPrice,
    required this.quantity,
    required this.selectedColor,
    required this.selectedSize,
    required this.deliveryAddress,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImage: map['productImage'] ?? '',
      totalPrice: (map['totalPrice'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      selectedColor: map['selectedColor'] ?? '',
      selectedSize: map['selectedSize'] ?? '',
      deliveryAddress: map['deliveryAddress'] ?? '',
      paymentMethod: map['paymentMethod'] ?? '',
      status: map['status'] ?? 'pending',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'totalPrice': totalPrice,
      'quantity': quantity,
      'selectedColor': selectedColor,
      'selectedSize': selectedSize,
      'deliveryAddress': deliveryAddress,
      'paymentMethod': paymentMethod,
      'status': status,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }
}
