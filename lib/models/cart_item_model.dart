class CartItemModel {
  final String id;
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final int quantity;
  final String selectedColor;
  final String selectedSize;
  final String category;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.quantity,
    required this.selectedColor,
    required this.selectedSize,
    required this.category,
  });

  double get totalPrice => price * quantity;

  factory CartItemModel.fromMap(Map<String, dynamic> map, String id) {
    return CartItemModel(
      id: id,
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImage: map['productImage'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      selectedColor: map['selectedColor'] ?? '',
      selectedSize: map['selectedSize'] ?? '',
      category: map['category'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'quantity': quantity,
      'selectedColor': selectedColor,
      'selectedSize': selectedSize,
      'category': category,
    };
  }

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(
      id: id,
      productId: productId,
      productName: productName,
      productImage: productImage,
      price: price,
      quantity: quantity ?? this.quantity,
      selectedColor: selectedColor,
      selectedSize: selectedSize,
      category: category,
    );
  }
}

class PaymentMethodModel {
  final String id;
  final String userId;
  final String type; // mastercard, paypal, visa
  final String cardHolderName;
  final String cardNumber;
  double balance;

  PaymentMethodModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.cardHolderName,
    required this.cardNumber,
    required this.balance,
  });

  factory PaymentMethodModel.fromMap(Map<String, dynamic> map, String id) {
    return PaymentMethodModel(
      id: id,
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      cardHolderName: map['cardHolderName'] ?? '',
      cardNumber: map['cardNumber'] ?? '',
      balance: (map['balance'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'type': type,
      'cardHolderName': cardHolderName,
      'cardNumber': cardNumber,
      'balance': balance,
    };
  }

  String get maskedNumber {
    if (cardNumber.length < 4) return cardNumber;
    return '**** **** **** ${cardNumber.substring(cardNumber.length - 4)}';
  }

  String get displayName {
    switch (type.toLowerCase()) {
      case 'mastercard':
        return 'Mastercard';
      case 'visa':
        return 'Visa';
      case 'paypal':
        return 'PayPal';
      default:
        return type;
    }
  }
}
