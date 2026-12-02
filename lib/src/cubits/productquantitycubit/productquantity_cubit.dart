import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductQuantityCubit extends Cubit<double> {
  final String productId;
  final String image;
  final double price;
  final String name;
  final String categoryId;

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

  Future<DocumentReference<Map<String, dynamic>>> _cartRef() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('Sign in to update your cart.');
    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('products')
        .doc(productId);
  }

  Future<void> increment() async {
    final ref = await _cartRef();
    final newQuantity = state + 1;
    await ref.set(_cartData(newQuantity), SetOptions(merge: true));
    emit(newQuantity);
  }

  Future<void> decrement() async {
    if (state <= 0) return;
    final ref = await _cartRef();
    final newQuantity = state - 1;
    if (newQuantity == 0) {
      await ref.delete();
    } else {
      await ref.set(_cartData(newQuantity), SetOptions(merge: true));
    }
    emit(newQuantity);
  }
}