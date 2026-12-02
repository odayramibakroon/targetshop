import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:rxdart/rxdart.dart';
import 'package:targetshop/src/features/favorites/data/models/favorite_product_model.dart';

abstract class FavoriteProductRemoteDataSource {
  Stream<List<FavoriteProductModel>> getFavoriteProducts();
}

class FavoriteProductRemoteDataSourceImpl
    implements FavoriteProductRemoteDataSource {
  final FirebaseFirestore firestore;

  FavoriteProductRemoteDataSourceImpl({required this.firestore});

  @override
  Stream<List<FavoriteProductModel>> getFavoriteProducts() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value(<FavoriteProductModel>[]);

    return firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .snapshots()
        .switchMap((favorites) {
      if (favorites.docs.isEmpty) {
        return Stream.value(<FavoriteProductModel>[]);
      }

      final streams = favorites.docs.map((favorite) {
        final data = favorite.data();
        final categoryId = (data['categoryId'] ?? '').toString();
        final productId = (data['productId'] ?? favorite.id).toString();
        if (categoryId.isEmpty || productId.isEmpty) {
          return Stream.value<FavoriteProductModel?>(null);
        }

        final productStream = firestore
            .collection('categories')
            .doc(categoryId)
            .collection('products')
            .doc(productId)
            .snapshots();

        final quantityStream = firestore
            .collection('users')
            .doc(user.uid)
            .collection('products')
            .doc(productId)
            .snapshots()
            .map((doc) {
          final raw = doc.data()?['quantity'];
          return raw is num ? raw.toDouble() : 0.0;
        });

        return Rx.combineLatest2(
          productStream,
          quantityStream,
          (product, quantity) {
            if (!product.exists) return null;
            final productData = product.data() ?? <String, dynamic>{};
            final rawPrice = productData['price'];
            return FavoriteProductModel(
              id: product.id,
              name: (productData['name'] ?? '').toString(),
              details: (productData['details'] ?? '').toString(),
              price: rawPrice is num ? rawPrice.toDouble() : 0.0,
              image: (productData['image'] ??
                      productData['imageUrl'] ??
                      '')
                  .toString(),
              quantity: quantity,
              categoryId: categoryId,
              like: true,
            );
          },
        );
      }).toList();

      return Rx.combineLatestList<FavoriteProductModel?>(streams)
          .map((items) => items.whereType<FavoriteProductModel>().toList());
    });
  }
}