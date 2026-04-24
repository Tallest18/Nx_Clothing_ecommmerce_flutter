class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final String category;
  final String brand;
  final List<String> imageUrls;
  final List<String> colors;
  final List<String> sizes;
  final double rating;
  final int reviewCount;
  final String vendorId;
  final DateTime createdAt;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.category,
    required this.brand,
    required this.imageUrls,
    required this.colors,
    required this.sizes,
    required this.rating,
    required this.reviewCount,
    required this.vendorId,
    required this.createdAt,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductModel(
      id: id,
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: (map['originalPrice'] ?? 0).toDouble(),
      category: map['category'] ?? '',
      brand: map['brand'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      colors: List<String>.from(map['colors'] ?? []),
      sizes: List<String>.from(map['sizes'] ?? []),
      rating: (map['rating'] ?? 0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      vendorId: map['vendorId'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'category': category,
      'brand': brand,
      'imageUrls': imageUrls,
      'colors': colors,
      'sizes': sizes,
      'rating': rating,
      'reviewCount': reviewCount,
      'vendorId': vendorId,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  bool get hasDiscount => originalPrice > price;
  double get discountPercent =>
      hasDiscount ? ((originalPrice - price) / originalPrice * 100) : 0;
}
