import 'package:targetshop/src/core/widgets/app_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:targetshop/src/features/home/presentation/widgets/shimmeruser.dart';
import 'package:targetshop/src/features/users/cubit/user_cubit.dart';

import '../../../../core/config/config.dart';
import '../../cubit/products_cubit.dart';
import 'list_products.dart';

class ShowProducts extends StatelessWidget {
  final String categoryId;

  const ShowProducts({super.key, required this.categoryId});

  Future<bool> _isAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    final snapshot =
        await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
    final role = (snapshot.data()?['role'] ?? '').toString().toLowerCase();
    return role == 'admin' || role == 'مدير' || role == 'ادم';
  }

  Future<void> _addProduct(BuildContext context) async {
    try {
      if (!await _isAdmin()) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Only an administrator can add products.')),
        );
        return;
      }

      if (!context.mounted) return;
      final draft = await showDialog<_ProductDraft>(
        context: context,
        builder: (_) => const _AddProductDialog(),
      );
      if (draft == null) return;

      await FirebaseFirestore.instance
          .collection('categories')
          .doc(categoryId)
          .collection('products')
          .add({
        'categoryId': categoryId,
        'name': draft.name,
        'details': draft.details,
        'image': draft.imageUrl,
        'imageUrl': draft.imageUrl,
        'price': draft.price,
        'quantity': 0,
        'like': false,
        'active': true,
        'createdAt': FieldValue.serverTimestamp(),
        'createdBy': FirebaseAuth.instance.currentUser?.uid,
      });

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product added successfully.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not add product: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      floatingActionButton: FutureBuilder<bool>(
        future: _isAdmin(),
        builder: (context, snapshot) {
          if (snapshot.data != true) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: () => _addProduct(context),
            tooltip: 'Add product',
            child: const Icon(Icons.add),
          );
        },
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: BlocBuilder<UserCubit, UserState>(
                builder: (context, state) {
                  if (state is UserLoading) return const SkeletonListuser();
                  if (state is UserLoaded) {
                    final user = state.user;
                    return Row(
                      children: [
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: Colors.grey.shade200,
                          child: ClipOval(
                            child: AppNetworkImage(
                              url: user.image,
                              width: 60,
                              height: 60,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '${user.firstname} ${user.lastname}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (user.isVerified)
                          const Icon(
                            Icons.verified,
                            size: 16,
                            color: Color.fromARGB(255, 74, 130, 255),
                          ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  filled: true,
                  fillColor: Colors.grey[200],
                ),
              ),
            ),
          ),
          BlocProvider(
            create: (context) {
              final cubit = ProductsCubit(getProductsByCategory: getIt());
              cubit.fetchProducts(categoryId);
              return cubit;
            },
            child: ListProducts(categoryId: categoryId),
          ),
        ],
      ),
    );
  }
}

class _ProductDraft {
  final String name;
  final String details;
  final String imageUrl;
  final double price;

  const _ProductDraft({
    required this.name,
    required this.details,
    required this.imageUrl,
    required this.price,
  });
}

class _AddProductDialog extends StatefulWidget {
  const _AddProductDialog();

  @override
  State<_AddProductDialog> createState() => _AddProductDialogState();
}

class _AddProductDialogState extends State<_AddProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _details = TextEditingController();
  final _imageUrl = TextEditingController();
  final _price = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    _imageUrl.dispose();
    _price.dispose();
    super.dispose();
  }

  String? _validateImageUrl(String? value) {
    final raw = value?.trim() ?? '';
    final uri = Uri.tryParse(raw);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty) {
      return 'Enter a valid HTTPS image link';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final price = double.parse(_price.text.trim());
    Navigator.of(context).pop(
      _ProductDraft(
        name: _name.text.trim(),
        details: _details.text.trim(),
        imageUrl: _imageUrl.text.trim(),
        price: price,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add product'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Product name'),
                  textInputAction: TextInputAction.next,
                  validator: (value) =>
                      (value?.trim().isEmpty ?? true) ? 'Name is required' : null,
                ),
                TextFormField(
                  controller: _details,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  textInputAction: TextInputAction.next,
                ),
                TextFormField(
                  controller: _imageUrl,
                  decoration: const InputDecoration(
                    labelText: 'Image URL',
                    hintText: 'https://example.com/product.jpg',
                    helperText: 'Paste a direct link to the product image.',
                  ),
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.next,
                  validator: _validateImageUrl,
                ),
                TextFormField(
                  controller: _price,
                  decoration: const InputDecoration(labelText: 'Price (EGP)'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.done,
                  validator: (value) {
                    final price = double.tryParse(value?.trim() ?? '');
                    if (price == null || !price.isFinite || price <= 0) {
                      return 'Enter a price greater than zero';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 12),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _imageUrl,
                  builder: (context, value, _) {
                    final uri = Uri.tryParse(value.text.trim());
                    if (uri == null ||
                        uri.scheme != 'https' ||
                        uri.host.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        value.text.trim(),
                        height: 120,
                        width: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) => const Text(
                          'Image preview is unavailable. Check the link.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Add'),
        ),
      ],
    );
  }
}
