import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:targetshop/src/features/cart/cubit/cart_state.dart';
import 'package:targetshop/src/features/cart/domain/usecases/stream_user_products_use_case.dart';
import 'package:targetshop/src/features/home/data/models/products_model.dart';

class CartCubit extends Cubit<CartState> {
  final StreamUserProductsUseCase streamUserProductsUseCase;
  StreamSubscription<List<ProductsModel>>? _subscription;

  CartCubit(this.streamUserProductsUseCase) : super(CartInitial());

  Stream<List<ProductsModel>> loadCartProducts() {
    emit(CartLoading());
    _subscription?.cancel();

    final stream = streamUserProductsUseCase().asBroadcastStream();
    _subscription = stream.listen(
      (products) {
        if (!isClosed) emit(CartLoaded(products));
      },
      onError: (error) {
        if (!isClosed) emit(CartError(error.toString()));
      },
    );
    return stream;
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}