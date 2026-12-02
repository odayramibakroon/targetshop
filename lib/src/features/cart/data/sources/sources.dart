import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:targetshop/src/features/home/data/models/products_model.dart';

abstract class CartRemoteDataSource {
  Stream<List<ProductsModel>> streamUserProducts();
}

class CartRemoteDataSourceImp implements CartRemoteDataSource {
  @override
  Stream<List<ProductsModel>> streamUserProducts() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return Stream.value(<ProductsModel>[]);

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('products')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductsModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }
}