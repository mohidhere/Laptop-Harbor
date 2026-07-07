import 'package:cloud_firestore/cloud_firestore.dart';

DateTime _readDate(Object? value) {
  if (value is Timestamp) return value.toDate();
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
  return DateTime.now();
}

double _readDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse('$value') ?? 0;
}

int _readInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse('$value') ?? 0;
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.address,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String address;
  final DateTime createdAt;

  factory AppUser.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return AppUser(
      id: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String? ?? '',
      createdAt: _readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

class CategoryModel {
  const CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.description,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String icon;
  final String description;
  final DateTime createdAt;

  factory CategoryModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CategoryModel(
      id: doc.id,
      name: data['name'] as String? ?? '',
      icon: data['icon'] as String? ?? 'laptop_mac',
      description: data['description'] as String? ?? '',
      createdAt: _readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'icon': icon,
        'description': description,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.brand,
    required this.category,
    required this.price,
    required this.discount,
    required this.stock,
    required this.rating,
    required this.imageUrl,
    required this.imagePublicId,
    required this.imageUrls,
    required this.createdAt,
    required this.updatedAt,
    this.specs = const {},
    this.featured = false,
  });

  final String id;
  final String name;
  final String description;
  final String brand;
  final String category;
  final double price;
  final double discount;
  final int stock;
  final double rating;
  final String imageUrl;
  final String imagePublicId;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, String> specs;
  final bool featured;

  double get salePrice => price - (price * discount / 100);
  bool get isLowStock => stock <= 5;

  factory Product.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawSpecs = data['specs'];
    final urls = (data['imageUrls'] as List?)?.whereType<String>().toList() ?? const [];
    return Product(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      category: data['category'] as String? ?? '',
      price: _readDouble(data['price']),
      discount: _readDouble(data['discount']),
      stock: _readInt(data['stock']),
      rating: _readDouble(data['rating']),
      imageUrl: data['imageUrl'] as String? ?? '',
      imagePublicId: data['imagePublicId'] as String? ?? '',
      imageUrls: urls.isEmpty && (data['imageUrl'] as String? ?? '').isNotEmpty ? [data['imageUrl'] as String] : urls,
      createdAt: _readDate(data['createdAt']),
      updatedAt: _readDate(data['updatedAt']),
      specs: rawSpecs is Map ? rawSpecs.map((key, value) => MapEntry('$key', '$value')) : const {},
      featured: data['featured'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'brand': brand,
        'category': category,
        'price': price,
        'discount': discount,
        'stock': stock,
        'rating': rating,
        'imageUrl': imageUrl,
        'imagePublicId': imagePublicId,
        'imageUrls': imageUrls,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
        'specs': specs,
        'featured': featured,
      };

  Product copyWith({
    String? id,
    String? name,
    String? description,
    String? brand,
    String? category,
    double? price,
    double? discount,
    int? stock,
    double? rating,
    String? imageUrl,
    String? imagePublicId,
    List<String>? imageUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, String>? specs,
    bool? featured,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePublicId: imagePublicId ?? this.imagePublicId,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      specs: specs ?? this.specs,
      featured: featured ?? this.featured,
    );
  }
}

class Accessory {
  const Accessory({
    required this.id,
    required this.name,
    required this.description,
    required this.brand,
    required this.category,
    required this.price,
    required this.discount,
    required this.stock,
    required this.rating,
    required this.imageUrl,
    required this.imagePublicId,
    required this.imageUrls,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final String brand;
  final String category;
  final double price;
  final double discount;
  final int stock;
  final double rating;
  final String imageUrl;
  final String imagePublicId;
  final List<String> imageUrls;
  final DateTime createdAt;
  final DateTime updatedAt;

  double get salePrice => price - (price * discount / 100);
  bool get isLowStock => stock <= 5;

  factory Accessory.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final urls = (data['imageUrls'] as List?)?.whereType<String>().toList() ?? const [];
    return Accessory(
      id: doc.id,
      name: data['name'] as String? ?? '',
      description: data['description'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      category: data['category'] as String? ?? '',
      price: _readDouble(data['price']),
      discount: _readDouble(data['discount']),
      stock: _readInt(data['stock']),
      rating: _readDouble(data['rating']),
      imageUrl: data['imageUrl'] as String? ?? '',
      imagePublicId: data['imagePublicId'] as String? ?? '',
      imageUrls: urls.isEmpty && (data['imageUrl'] as String? ?? '').isNotEmpty ? [data['imageUrl'] as String] : urls,
      createdAt: _readDate(data['createdAt']),
      updatedAt: _readDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'description': description,
        'brand': brand,
        'category': category,
        'price': price,
        'discount': discount,
        'stock': stock,
        'rating': rating,
        'imageUrl': imageUrl,
        'imagePublicId': imagePublicId,
        'imageUrls': imageUrls,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };

  Accessory copyWith({
    String? id,
    String? name,
    String? description,
    String? brand,
    String? category,
    double? price,
    double? discount,
    int? stock,
    double? rating,
    String? imageUrl,
    String? imagePublicId,
    List<String>? imageUrls,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Accessory(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      stock: stock ?? this.stock,
      rating: rating ?? this.rating,
      imageUrl: imageUrl ?? this.imageUrl,
      imagePublicId: imagePublicId ?? this.imagePublicId,
      imageUrls: imageUrls ?? this.imageUrls,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class CartItem {
  const CartItem({
    required this.id,
    required this.userId,
    required this.productId,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.quantity,
    required this.createdAt,
    this.collection = 'products',
  });

  final String id;
  final String userId;
  final String productId;
  final String name;
  final double price;
  final String imageUrl;
  final int quantity;
  final DateTime createdAt;
  final String collection;

  double get total => price * quantity;

  factory CartItem.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return CartItem(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      productId: data['productId'] as String? ?? '',
      name: data['name'] as String? ?? '',
      price: _readDouble(data['price']),
      imageUrl: data['imageUrl'] as String? ?? '',
      quantity: _readInt(data['quantity']),
      createdAt: _readDate(data['createdAt']),
      collection: data['collection'] as String? ?? 'products',
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'productId': productId,
        'name': name,
        'price': price,
        'imageUrl': imageUrl,
        'quantity': quantity,
        'createdAt': Timestamp.fromDate(createdAt),
        'collection': collection,
      };
}

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.email,
    required this.phone,
    required this.address,
    required this.items,
    required this.subtotal,
    required this.shipping,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String customerName;
  final String email;
  final String phone;
  final String address;
  final List<Map<String, dynamic>> items;
  final double subtotal;
  final double shipping;
  final double tax;
  final double total;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory OrderModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return OrderModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
      address: data['address'] as String? ?? '',
      items: (data['items'] as List?)?.map((item) => Map<String, dynamic>.from(item as Map)).toList() ?? const [],
      subtotal: _readDouble(data['subtotal']),
      shipping: _readDouble(data['shipping']),
      tax: _readDouble(data['tax']),
      total: _readDouble(data['total']),
      paymentMethod: data['paymentMethod'] as String? ?? 'Cash on Delivery',
      status: data['status'] as String? ?? 'Processing',
      createdAt: _readDate(data['createdAt']),
      updatedAt: _readDate(data['updatedAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'customerName': customerName,
        'email': email,
        'phone': phone,
        'address': address,
        'items': items,
        'subtotal': subtotal,
        'shipping': shipping,
        'tax': tax,
        'total': total,
        'paymentMethod': paymentMethod,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
        'updatedAt': Timestamp.fromDate(updatedAt),
      };
}

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.userId,
    required this.productId,
    required this.customerName,
    required this.productName,
    required this.rating,
    required this.comment,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String productId;
  final String customerName;
  final String productName;
  final double rating;
  final String comment;
  final String status;
  final DateTime createdAt;

  factory ReviewModel.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return ReviewModel(
      id: doc.id,
      userId: data['userId'] as String? ?? '',
      productId: data['productId'] as String? ?? '',
      customerName: data['customerName'] as String? ?? '',
      productName: data['productName'] as String? ?? '',
      rating: _readDouble(data['rating']),
      comment: data['comment'] as String? ?? '',
      status: data['status'] as String? ?? 'Pending',
      createdAt: _readDate(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'productId': productId,
        'customerName': customerName,
        'productName': productName,
        'rating': rating,
        'comment': comment,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };
}
