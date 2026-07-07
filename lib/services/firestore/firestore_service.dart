import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/entities.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
    : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get products =>
      _db.collection('products');
  CollectionReference<Map<String, dynamic>> get accessories =>
      _db.collection('accessories');
  CollectionReference<Map<String, dynamic>> get categories =>
      _db.collection('categories');
  CollectionReference<Map<String, dynamic>> get orders =>
      _db.collection('orders');
  CollectionReference<Map<String, dynamic>> get wishlist =>
      _db.collection('wishlist');
  CollectionReference<Map<String, dynamic>> get cart => _db.collection('cart');
  CollectionReference<Map<String, dynamic>> get reviews =>
      _db.collection('reviews');
  CollectionReference<Map<String, dynamic>> get notifications =>
      _db.collection('notifications');

  Future<void> createUserProfile(AppUser user) =>
      users.doc(user.id).set(user.toMap(), SetOptions(merge: true));

  Stream<AppUser?> userStream(String uid) {
    return users
        .doc(uid)
        .snapshots()
        .map((doc) => doc.exists ? AppUser.fromDoc(doc) : null);
  }

  Stream<List<AppUser>> usersStream() {
    return users
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(AppUser.fromDoc).toList());
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      users.doc(uid).update(data);

  Stream<List<CategoryModel>> categoriesStream() {
    return categories
        .orderBy('name')
        .snapshots()
        .map((snap) => snap.docs.map(CategoryModel.fromDoc).toList());
  }

  Future<String> upsertCategory(CategoryModel category) async {
    final doc = category.id.isEmpty
        ? categories.doc()
        : categories.doc(category.id);
    await doc.set(category.toMap(), SetOptions(merge: true));
    return doc.id;
  }

  Future<void> deleteCategory(String id) => categories.doc(id).delete();

  Stream<List<Product>> productsStream({String? category, String? query}) {
    Query<Map<String, dynamic>> ref = products.orderBy(
      'createdAt',
      descending: true,
    );
    if (category != null && category.isNotEmpty) {
      ref = ref.where('category', isEqualTo: category);
    }
    return ref.snapshots().map((snap) {
      final products = snap.docs.map(Product.fromDoc).toList();
      if (query == null || query.trim().isEmpty) return products;
      final needle = query.toLowerCase();
      return products.where((product) {
        return product.name.toLowerCase().contains(needle) ||
            product.brand.toLowerCase().contains(needle) ||
            product.category.toLowerCase().contains(needle);
      }).toList();
    });
  }

  Stream<List<Product>> featuredProductsStream() {
    return products
        .where('featured', isEqualTo: true)
        .snapshots()
        .map((snap) {
          final productList = snap.docs.map(Product.fromDoc).toList();
          // Sort by createdAt in Dart to avoid composite index requirement
          productList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return productList;
        })
        .handleError((error) {
          print('Error fetching featured products: $error');
          return <Product>[];
        });
  }

  Stream<List<Product>> getFeaturedLaptops() {
    return products
        .where('featured', isEqualTo: true)
        .snapshots()
        .map((snap) {
          final productList = snap.docs.map(Product.fromDoc).toList();
          // Sort by createdAt in Dart to avoid composite index requirement
          productList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          return productList;
        })
        .handleError((error) {
          print('Error fetching featured laptops: $error');
          return <Product>[];
        });
  }

  Future<void> updateFeaturedStatus(String id, bool featured) async {
    try {
      await products.doc(id).update({
        'featured': featured,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      print('Error updating featured status: $e');
      rethrow;
    }
  }

  Stream<List<Product>> lowStockProductsStream() {
    return products
        .where('stock', isLessThanOrEqualTo: 5)
        .limit(20)
        .snapshots()
        .map((snap) => snap.docs.map(Product.fromDoc).toList());
  }

  Future<String> upsertProduct(Product product) async {
    final doc = product.id.isEmpty ? products.doc() : products.doc(product.id);
    await doc.set(
      product.copyWith(id: doc.id, updatedAt: DateTime.now()).toMap(),
      SetOptions(merge: true),
    );
    return doc.id;
  }

  Future<void> deleteProduct(String id) => products.doc(id).delete();

  Stream<List<Accessory>> accessoriesStream({String? category, String? query}) {
    Query<Map<String, dynamic>> ref = accessories.orderBy(
      'createdAt',
      descending: true,
    );
    if (category != null && category.isNotEmpty) {
      ref = ref.where('category', isEqualTo: category);
    }
    return ref.snapshots().map((snap) {
      final accessories = snap.docs.map(Accessory.fromDoc).toList();
      if (query == null || query.trim().isEmpty) return accessories;
      final needle = query.toLowerCase();
      return accessories.where((accessory) {
        return accessory.name.toLowerCase().contains(needle) ||
            accessory.brand.toLowerCase().contains(needle) ||
            accessory.category.toLowerCase().contains(needle);
      }).toList();
    });
  }

  Stream<List<Accessory>> featuredAccessoriesStream() {
    return accessories
        .orderBy('rating', descending: true)
        .limit(10)
        .snapshots()
        .map((snap) => snap.docs.map(Accessory.fromDoc).toList());
  }

  Future<String> upsertAccessory(Accessory accessory) async {
    final doc = accessory.id.isEmpty ? accessories.doc() : accessories.doc(accessory.id);
    await doc.set(
      accessory.copyWith(id: doc.id, updatedAt: DateTime.now()).toMap(),
      SetOptions(merge: true),
    );
    return doc.id;
  }

  Future<void> deleteAccessory(String id) => accessories.doc(id).delete();

  Stream<List<CartItem>> cartStream(String userId) {
    return cart
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) => snap.docs.map(CartItem.fromDoc).toList());
  }

  Future<void> addToCart(
    String userId,
    Product product, {
    int quantity = 1,
  }) async {
    final existing = await cart
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: product.id)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      final current = CartItem.fromDoc(doc).quantity;
      await doc.reference.update({'quantity': current + quantity});
      return;
    }
    await cart.add(
      CartItem(
        id: '',
        userId: userId,
        productId: product.id,
        name: product.name,
        price: product.salePrice,
        imageUrl: product.imageUrl,
        quantity: quantity,
        createdAt: DateTime.now(),
        collection: 'products',
      ).toMap(),
    );
  }

  Future<void> addAccessoryToCart(
    String userId,
    Accessory accessory, {
      int quantity = 1,
    }) async {
    final existing = await cart
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: accessory.id)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      final doc = existing.docs.first;
      final current = CartItem.fromDoc(doc).quantity;
      await doc.reference.update({'quantity': current + quantity});
      return;
    }
    await cart.add(
      CartItem(
        id: '',
        userId: userId,
        productId: accessory.id,
        name: accessory.name,
        price: accessory.salePrice,
        imageUrl: accessory.imageUrl,
        quantity: quantity,
        createdAt: DateTime.now(),
        collection: 'accessories',
      ).toMap(),
    );
  }

  Future<void> updateCartQuantity(String itemId, int quantity) {
    if (quantity <= 0) return cart.doc(itemId).delete();
    return cart.doc(itemId).update({'quantity': quantity});
  }

  Future<void> clearCart(String userId) async {
    final snap = await cart.where('userId', isEqualTo: userId).get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Stream<List<String>> wishlistIdsStream(String userId, {String? collection}) {
    final ref = wishlist.where('userId', isEqualTo: userId);
    return ref.snapshots().map((snap) {
      return snap.docs.where((doc) {
        final docCollection = doc['collection'] as String?;
        if (collection == null || collection.isEmpty) {
          return docCollection == null || docCollection == 'products' || docCollection == 'accessories';
        }
        return docCollection == collection || (docCollection == null && collection == 'products');
      }).map((doc) {
        final itemId = doc['itemId'] as String? ?? doc['productId'] as String? ?? '';
        return itemId;
      }).where((id) => id.isNotEmpty).toList();
    });
  }

  Stream<List<Product>> wishlistProductsStream(String userId) {
    return wishlist.where('userId', isEqualTo: userId).snapshots().asyncMap((
      snap,
    ) async {
      final ids = snap.docs
          .where((doc) {
            final docCollection = doc['collection'] as String?;
            return docCollection == null || docCollection == 'products';
          })
          .map((doc) => doc['itemId'] as String? ?? doc['productId'] as String? ?? '')
          .where((id) => id.isNotEmpty)
          .toList();
      if (ids.isEmpty) return <Product>[];
      final chunks = <List<String>>[];
      for (var i = 0; i < ids.length; i += 10) {
        chunks.add(ids.sublist(i, i + 10 > ids.length ? ids.length : i + 10));
      }
      final docs = await Future.wait(
        chunks.map(
          (chunk) => products.where(FieldPath.documentId, whereIn: chunk).get(),
        ),
      );
      return docs.expand((snap) => snap.docs).map(Product.fromDoc).toList();
    });
  }

  Future<void> toggleWishlist(String userId, Product product) async {
    await _toggleWishlistEntry(
      userId: userId,
      itemId: product.id,
      collection: 'products',
      name: product.name,
      imageUrl: product.imageUrl,
    );
  }

  Future<void> toggleAccessoryWishlist(String userId, Accessory accessory) async {
    await _toggleWishlistEntry(
      userId: userId,
      itemId: accessory.id,
      collection: 'accessories',
      name: accessory.name,
      imageUrl: accessory.imageUrl,
    );
  }

  Future<void> _toggleWishlistEntry({
    required String userId,
    required String itemId,
    required String collection,
    required String name,
    required String imageUrl,
  }) async {
    final existing = await wishlist
        .where('userId', isEqualTo: userId)
        .where('collection', isEqualTo: collection)
        .where('itemId', isEqualTo: itemId)
        .limit(1)
        .get();
    if (existing.docs.isNotEmpty) {
      await existing.docs.first.reference.delete();
      return;
    }

    final legacy = await wishlist
        .where('userId', isEqualTo: userId)
        .where('productId', isEqualTo: itemId)
        .limit(1)
        .get();
    if (legacy.docs.isNotEmpty) {
      await legacy.docs.first.reference.delete();
    }

    await wishlist.add({
      'userId': userId,
      'itemId': itemId,
      'collection': collection,
      'name': name,
      'imageUrl': imageUrl,
      'createdAt': Timestamp.now(),
    });
  }

  Future<String> createOrder(OrderModel order) async {
    final ref = await orders.add(order.toMap());
    final batch = _db.batch();
    for (final item in order.items) {
      final productId = item['productId'] as String? ?? '';
      final quantity = item['quantity'] as int? ?? 1;
      final collection = item['collection'] as String? ?? 'products';
      if (productId.isNotEmpty) {
        final ref = collection == 'accessories'
            ? accessories.doc(productId)
            : products.doc(productId);
        batch.update(ref, {
          'stock': FieldValue.increment(-quantity),
        });
      }
    }
    await batch.commit();
    await clearCart(order.userId);
    await notifications.add({
      'userId': order.userId,
      'title': 'Order placed',
      'body':
          'Your order #${ref.id.substring(0, 8).toUpperCase()} is now processing.',
      'createdAt': Timestamp.now(),
      'read': false,
    });
    return ref.id;
  }

  Stream<List<OrderModel>> userOrdersStream(String userId) {
    return orders
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final list = snap.docs.map(OrderModel.fromDoc).toList();
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return list;
    });
  }

  Stream<List<OrderModel>> ordersStream() {
    return orders
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map(OrderModel.fromDoc).toList());
  }

  Future<void> updateOrderStatus(String id, String status) {
    return orders.doc(id).update({
      'status': status,
      'updatedAt': Timestamp.now(),
    });
  }

  Stream<List<ReviewModel>> reviewsStream({String? productId}) {
    Query<Map<String, dynamic>> ref = reviews.orderBy(
      'createdAt',
      descending: true,
    );
    if (productId != null) ref = ref.where('productId', isEqualTo: productId);
    return ref.snapshots().map(
      (snap) => snap.docs.map(ReviewModel.fromDoc).toList(),
    );
  }

  Future<void> addReview(ReviewModel review) => reviews.add(review.toMap());

  Future<void> updateReviewStatus(String id, String status) =>
      reviews.doc(id).update({'status': status});

  Future<void> createSupportRequest({
    required String userId,
    required String message,
  }) {
    return notifications.add({
      'userId': userId,
      'type': 'support',
      'title': 'Support request',
      'body': message,
      'createdAt': Timestamp.now(),
      'read': false,
    });
  }

  Future<Map<String, num>> dashboardTotals() async {
    final productSnap = await products.get();
    final orderSnap = await orders.get();
    final userSnap = await users.get();
    final totalRevenue = orderSnap.docs.fold<double>(
      0,
      (total, doc) => total + ((doc.data()['total'] as num?)?.toDouble() ?? 0),
    );
    final lowStock = productSnap.docs
        .where((doc) => ((doc.data()['stock'] as num?)?.toInt() ?? 0) <= 5)
        .length;
    return {
      'revenue': totalRevenue,
      'orders': orderSnap.size,
      'customers': userSnap.size,
      'products': productSnap.size,
      'lowStock': lowStock,
    };
  }

  Stream<int> featuredProductCountStream() {
    return products
        .where('featured', isEqualTo: true)
        .snapshots()
        .map((snap) => snap.size);
  }
}
