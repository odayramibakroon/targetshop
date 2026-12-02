import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meta/meta.dart';

import '../data/models/products_model.dart';
import '../domain/usecases/getproducts.dart';

part 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  final GetProductsByCategoryUseCase getProductsByCategory;
  StreamSubscription<List<ProductsModel>>? _subscription;

  ProductsCubit({required this.getProductsByCategory})
      : super(ProductsInitial());

  void fetchProducts(String categoryId) {
    emit(ProductsLoading());
    _subscription?.cancel();
    _subscription = getProductsByCategory(categoryId: categoryId).listen(
      (products) => emit(ProductsLoaded(products)),
      onError: (error) => emit(ProductsError(error.toString())),
    );
  }

  Future<void> minProduct({
    required String productId,
    required double currentQuantity,
    required String categoryId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || currentQuantity <= 0) return;

    final item = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('products')
        .doc(productId);

    final nextQuantity = currentQuantity - 1;
    if (nextQuantity <= 0) {
      await item.delete();
    } else {
      await item.set({
        'quantity': nextQuantity,
        'categoryId': categoryId,
      }, SetOptions(merge: true));
    }
  }

  Future<void> addProduct({
    required String productId,
    required double currentQuantity,
    required String categoryId,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to update your cart.');

    final item = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('products')
        .doc(productId);

    await item.set({
      'quantity': currentQuantity + 1,
      'categoryId': categoryId,
    }, SetOptions(merge: true));
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
