import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/categories_entity.dart';
import '../models/products_model.dart';

abstract class HomeRemoteDataSource {
  Future<List<Category>> getCategories();
  Future<void> addCategory(Category category);
  Stream<List<ProductsModel>> getProducts({required String categoryId});

  Future<void> toggleLike({
    required String categoryId,
    required String productId,
    required bool isLiked,
  });
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  final FirebaseFirestore firestore;

  HomeRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<Category>> getCategories() async {
    final snapshot = await firestore.collection('categories').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Category(
        id: doc.id,
        name: (data['name'] ?? '').toString(),
        details: (data['details'] ?? '').toString(),
        image: (data['image'] ?? data['imageUrl'] ?? '').toString(),
      );
    }).toList();
  }

  @override
  Stream<List<ProductsModel>> getProducts({required String categoryId}) {
    final user = FirebaseAuth.instance.currentUser;

    return firestore
        .collection('categories')
        .doc(categoryId)
        .collection('products')
        .snapshots()
        .asyncMap((productsSnapshot) async {
      Set<String> favoriteIds = <String>{};
      Map<String, double> userQuantities = <String, double>{};

      // The public product catalog can be browsed before sign-in.
      // Personal favorites and cart quantities are loaded only for signed-in users.
      if (user != null) {
        final userRef = firestore.collection('users').doc(user.uid);
        final results = await Future.wait([
          userRef.collection('favorites').get(),
          userRef.collection('products').get(),
        ]);

        favoriteIds = results[0].docs
            .map((doc) => (doc.data()['productId'] ?? doc.id).toString())
            .toSet();

        userQuantities = {
          for (final doc in results[1].docs)
            doc.id: (doc.data()['quantity'] is num)
                ? (doc.data()['quantity'] as num).toDouble()
                : 0.0,
        };
      }

      return productsSnapshot.docs.map((doc) {
        final data = doc.data();
        final price = data['price'];
        return ProductsModel(
          id: doc.id,
          name: (data['name'] ?? '').toString(),
          details: (data['details'] ?? '').toString(),
          price: price is num ? price.toDouble() : 0.0,
          image: (data['image'] ?? data['imageUrl'] ?? '').toString(),
          quantity: userQuantities[doc.id] ?? 0.0,
          categoryId: categoryId,
          like: favoriteIds.contains(doc.id),
        );
      }).toList();
    });
  }

  @override
  Future<void> toggleLike({
    required String categoryId,
    required String productId,
    required bool isLiked,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('Sign in to save favorites.');
    }

    final favoriteRef = firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(productId);

    if (isLiked) {
      await favoriteRef.set({
        'categoryId': categoryId,
        'productId': productId,
        'isLiked': true,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await favoriteRef.delete();
    }
  }

  @override
  Future<void> addCategory(Category category) async {
    await firestore.collection('categories').add({
      'name': category.name,
      'details': category.details,
      'image': category.image,
    });
  }
}
