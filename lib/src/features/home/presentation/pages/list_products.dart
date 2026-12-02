import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cubit/products_cubit.dart';
import '../../data/models/products_model.dart';
import '../widgets/FavoriteButtonAnimated.dart';
import '../widgets/skeleton_list_products.dart';
import 'package:targetshop/src/cubits/productquantitycubit/productquantity_cubit.dart';

class ListProducts extends StatelessWidget {
  final String categoryId;

  const ListProducts({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductsCubit, ProductsState>(
      builder: (context, state) {
        if (state is ProductsLoading || state is ProductsInitial) {
          return const SkeletonListProducts();
        }
        if (state is ProductsError) {
          return SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Center(child: Text('Could not load products: ${state.message}')),
            ),
          );
        }
        if (state is ProductsLoaded) {
          final products = state.products;
          if (products.isEmpty) {
            return const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No products in this category yet.')),
              ),
            );
          }
          return SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _ProductCard(
                product: products[index],
                categoryId: categoryId,
              ),
              childCount: products.length,
            ),
          );
        }
        return const SliverToBoxAdapter(child: SizedBox.shrink());
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductsModel product;
  final String categoryId;

  const _ProductCard({required this.product, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: CachedNetworkImage(
                  imageUrl: product.image,
                  width: 92,
                  height: 92,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const SizedBox(
                    width: 92,
                    height: 92,
                    child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                  ),
                  errorWidget: (_, __, ___) => const SizedBox(
                    width: 92,
                    height: 92,
                    child: Icon(Icons.image_not_supported_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        FavoriteButtonAnimated(
                          size: 24,
                          isLiked: product.like,
                          categoryId: categoryId,
                          productId: product.id,
                        ),
                      ],
                    ),
                    if (product.details.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(product.details, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${product.price.toStringAsFixed(2)} EGP',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        BlocProvider(
                          create: (_) => ProductQuantityCubit(
                            productId: product.id,
                            categoryId: categoryId,
                            initialQuantity: product.quantity,
                            image: product.image,
                            price: product.price,
                            name: product.name,
                          ),
                          child: BlocBuilder<ProductQuantityCubit, double>(
                            builder: (context, quantity) => Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: quantity > 0
                                      ? () => context.read<ProductQuantityCubit>().decrement()
                                      : null,
                                  icon: Icon(quantity <= 1 ? Icons.delete_outline : Icons.remove_circle_outline),
                                ),
                                Text(quantity.toInt().toString()),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => context.read<ProductQuantityCubit>().increment(),
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
