import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Temporary admin-only demo catalog seeder.
class DemoCatalogSeeder {
  DemoCatalogSeeder({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<void> replaceCatalog() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('يجب تسجيل الدخول بحساب المدير.');

    final userDoc = await _firestore.collection('users').doc(user.uid).get();
    final role = (userDoc.data()?['role'] ?? '').toString().toLowerCase();
    if (!['admin', 'مدير', 'ادم'].contains(role)) {
      throw StateError('هذه العملية متاحة للمدير فقط.');
    }

    final categoriesRef = _firestore.collection('categories');
    final existing = await categoriesRef.get();

    // Firestore does not cascade-delete subcollections.
    for (final category in existing.docs) {
      final products = await category.reference.collection('products').get();
      for (var i = 0; i < products.docs.length; i += 400) {
        final batch = _firestore.batch();
        for (final product in products.docs.skip(i).take(400)) {
          batch.delete(product.reference);
        }
        await batch.commit();
      }
    }
    for (var i = 0; i < existing.docs.length; i += 400) {
      final batch = _firestore.batch();
      for (final category in existing.docs.skip(i).take(400)) {
        batch.delete(category.reference);
      }
      await batch.commit();
    }

    final catalog = <_DemoCategory>[
      _DemoCategory('electronics', 'Electronics', 'Smart devices and everyday technology', 'https://images.unsplash.com/photo-1498049794561-7780e7231661', [
        _p('wireless-headphones', 'Wireless Headphones', 'Comfortable over-ear headphones with clear sound and long battery life.', 1299, 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e'),
        _p('smart-watch', 'Smart Watch', 'Track daily activity, check notifications and follow your workouts.', 1899, 'https://images.unsplash.com/photo-1523275335684-37898b6baf30'),
        _p('digital-camera', 'Digital Camera', 'Compact camera for crisp photos and travel memories.', 6499, 'https://images.unsplash.com/photo-1516035069371-29a1b244cc32'),
        _p('bluetooth-speaker', 'Bluetooth Speaker', 'Portable speaker with rich sound for home and outdoor use.', 899, 'https://images.unsplash.com/photo-1608043152269-423dbba4e7e1'),
        _p('smartphone', 'Smartphone', 'Modern smartphone with a vivid display and smooth everyday performance.', 9999, 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9'),
      ]),
      _DemoCategory('fashion', 'Fashion', 'Clothing and style essentials for every day', 'https://images.unsplash.com/photo-1483985988355-763728e1935b', [
        _p('classic-sneakers', 'Classic Sneakers', 'Versatile low-top sneakers designed for daily comfort.', 1199, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff'),
        _p('leather-handbag', 'Leather Handbag', 'Everyday handbag with a roomy and organized interior.', 1599, 'https://images.unsplash.com/photo-1584917865442-de89df76afd3'),
        _p('sunglasses', 'Sunglasses', 'Timeless sunglasses with lightweight frames for sunny days.', 499, 'https://images.unsplash.com/photo-1511499767150-a48a237f0083'),
        _p('minimal-watch', 'Minimal Wristwatch', 'A refined dial and simple design for everyday outfits.', 1399, 'https://images.unsplash.com/photo-1524805444758-089113d48a6d'),
        _p('urban-backpack', 'Urban Backpack', 'Practical backpack with space for daily essentials and a laptop.', 899, 'https://images.unsplash.com/photo-1553062407-98eeb64c6a62'),
      ]),
      _DemoCategory('home-living', 'Home & Living', 'Useful pieces for a comfortable home', 'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace', [
        _p('table-lamp', 'Modern Table Lamp', 'Warm ambient lighting with a minimal bedside design.', 799, 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c'),
        _p('ceramic-vase', 'Ceramic Vase', 'Decorative ceramic vase for flowers or a simple display.', 349, 'https://images.unsplash.com/photo-1578500494198-246f612d3b3d'),
        _p('soft-cushion', 'Soft Cushion', 'Textured cushion cover to refresh a sofa or reading nook.', 229, 'https://images.unsplash.com/photo-1584100936595-c0654b55a2e2'),
        _p('coffee-maker', 'Coffee Maker', 'Easy-to-use coffee maker for a fresh cup at home.', 2199, 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085'),
        _p('wall-clock', 'Wall Clock', 'Quiet wall clock with a clean face and easy-to-read numbers.', 599, 'https://images.unsplash.com/photo-1563861826100-9cb868fdbe1c'),
      ]),
      _DemoCategory('beauty-care', 'Beauty & Care', 'Personal care and beauty essentials', 'https://images.unsplash.com/photo-1596462502278-27bfdc403348', [
        _p('skincare-set', 'Skincare Set', 'Daily skincare essentials for cleansing and moisturizing.', 899, 'https://images.unsplash.com/photo-1601049541289-9b1b7bbbfe19'),
        _p('makeup-brushes', 'Makeup Brush Set', 'Soft brushes for smooth and even makeup application.', 399, 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9'),
        _p('fresh-perfume', 'Fresh Eau de Parfum', 'Fresh everyday fragrance in an elegant glass bottle.', 1199, 'https://images.unsplash.com/photo-1594035910387-fea47794261f'),
        _p('hair-dryer', 'Hair Dryer', 'Lightweight hair dryer with adjustable heat and airflow.', 999, 'https://images.unsplash.com/photo-1522338242992-e1a54906a8da'),
        _p('face-care', 'Face Care Cream', 'Light daily moisturizer for a simple care routine.', 249, 'https://images.unsplash.com/photo-1608248543803-ba4f8c70ae0b'),
      ]),
      _DemoCategory('sports-outdoors', 'Sports & Outdoors', 'Gear for movement and outdoor adventures', 'https://images.unsplash.com/photo-1517649763962-0c623066013b', [
        _p('yoga-mat', 'Yoga Mat', 'Non-slip exercise mat for stretching and home workouts.', 499, 'https://images.unsplash.com/photo-1599447421416-3414500d18a5'),
        _p('dumbbell-set', 'Dumbbell Set', 'Compact weights for strength training at home.', 1499, 'https://images.unsplash.com/photo-1583454110551-21f2fa2afe61'),
        _p('sports-bottle', 'Sports Water Bottle', 'Reusable bottle to keep water close during training.', 199, 'https://images.unsplash.com/photo-1602143407151-7111542de6e8'),
        _p('running-shoes', 'Running Shoes', 'Lightweight running shoes with cushioned support.', 1799, 'https://images.unsplash.com/photo-1542291026-7eec264c27ff'),
        _p('resistance-bands', 'Resistance Bands', 'Multi-level resistance bands for warmups and strength exercises.', 299, 'https://images.unsplash.com/photo-1598289431512-b97b0917affc'),
      ]),
    ];

    for (final category in catalog) {
      final categoryRef = categoriesRef.doc(category.id);
      final batch = _firestore.batch();
      batch.set(categoryRef, {
        'name': category.name,
        'details': category.details,
        'image': category.image,
      });
      for (final product in category.products) {
        batch.set(categoryRef.collection('products').doc(product.id), {
          'name': product.name,
          'details': product.details,
          'price': product.price,
          'image': product.image,
          'quantity': 20,
          'categoryId': category.id,
          'like': false,
        });
      }
      await batch.commit();
    }
  }

  static _DemoProduct _p(String id, String name, String details, double price, String image) =>
      _DemoProduct(id, name, details, price, image);
}

class _DemoCategory {
  const _DemoCategory(this.id, this.name, this.details, this.image, this.products);
  final String id, name, details, image;
  final List<_DemoProduct> products;
}

class _DemoProduct {
  const _DemoProduct(this.id, this.name, this.details, this.price, this.image);
  final String id, name, details, image;
  final double price;
}
