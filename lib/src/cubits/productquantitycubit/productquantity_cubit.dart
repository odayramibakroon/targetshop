import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductQuantityCubit extends Cubit<double> {
  final String productId;
  final String image;
  final double price;
  final String name;
  final String categoryId;
  final String uid = FirebaseAuth.instance.currentUser!.uid;

  ProductQuantityCubit({
    required this.productId,
    required this.image,
    required this.price,
    required this.name,
    required this.categoryId,
    required double initialQuantity,
  }) : super(initialQuantity);

  Map<String, dynamic> _cartData(double quantity) => {
        'quantity': quantity,
        'name': name,
        'image': image,
        'price': price,
        'categoryId': categoryId,
        'productId': productId,
      };

  Future<void> increment() async {
    final newQuantity = state + 1;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('products')
        .doc(productId);

    await ref.set(_cartData(newQuantity), SetOptions(merge: true));
    emit(newQuantity);
  }

  Future<void> decrement() async {
    if (state <= 0) return;

    final newQuantity = state - 1;
    final ref = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('products')
        .doc(productId);

    if (newQuantity == 0) {
      await ref.delete();
    } else {
      await ref.set(_cartData(newQuantity), SetOptions(merge: true));
    }
    emit(newQuantity);
  }
}
