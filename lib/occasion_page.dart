import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'flower_data.dart';

class OccasionFlower {
  final String name;
  final String price;
  final String image;
  final double rating;

  const OccasionFlower({
    required this.name,
    required this.price,
    required this.image,
    required this.rating,
  });
}

class OccasionPage extends StatelessWidget {
  final String occasion;

  const OccasionPage({
    super.key,
    required this.occasion,
  });

  // ==================== BIRTHDAY IMAGES ====================

  static const List<String> birthdayImages = [
    'assets/images/birthday_white_rose.jpg',
    'assets/images/pink_carnation_bouquet.jpg',
    'assets/images/fresh_garden_bouquet.jpg',
    'assets/images/sunshine_flower_bouquet.jpg',
    'assets/images/premium_biryhday_bouquet.jpg',
    'assets/images/pink_rose_bouquet.jpg',
    'assets/images/colorful_garbera_bouquet.jpg',
    'assets/images/mixed_flower_bouquet.jpg',
  ];

  // ==================== ANNIVERSARY IMAGES ====================

  static const List<String> anniversaryImages = [
    'assets/images/Classic Red Rose Bouquet.jpg',
    'assets/images/elegant_mixed_bouquet.jpg',
    'assets/images/pink_tulip_love_bouquet.jpg',
    'assets/images/white_elegance.jpg',
    'assets/images/romantic_red_roses.jpg',
    'assets/images/garden love bouquet.jpg',
    'assets/images/sweetheart_flower_bouquet.jpg',
    'assets/images/premium_anniversary.jpg',
  ];

  // ==================== CELEBRATION IMAGES ====================

  static const List<String> celebrationImages = [
    'assets/images/bright_rose.jpg',
    'assets/images/colorful_celebration.jpg',
    'assets/images/tulip_celebration.jpg',
    'assets/images/white_bloom.jpg',
    'assets/images/pink_party.jpg',
    'assets/images/fresh_garden.jpg',
    'assets/images/yelllow_celebration.jpg',
    'assets/images/premium_anniversarry.jpg',
  ];

  // ==================== JUST BECAUSE IMAGES ====================

  static const List<String> justBecauseImages = [
    'assets/images/sweet_pink.jpg',
    'assets/images/mixxed_flower.jpg',
    'assets/images/tulipp_flower.jpg',
    'assets/images/white_flower.jpg',
    'assets/images/pink_flower.jpg',
    'assets/images/simple_garden.jpg',
    'assets/images/sunny_day.jpg',
    'assets/images/special_flower.jpg',
  ];

  // ==================== CREATE FLOWERS ====================

  List<OccasionFlower> createFlowers(
      List<String> names,
      List<String> prices,
      List<String> images,
      ) {
    return List.generate(names.length, (index) {
      return OccasionFlower(
        name: names[index],
        price: prices[index],
        image: images[index % images.length],
        rating: 4.6 + (index % 4) * 0.1,
      );
    });
  }

  // ==================== BIRTHDAY FLOWERS ====================

  List<OccasionFlower> get birthdayFlowers => createFlowers(
    [
      'White Rose Bouquet',
      'Pink Carnation Bouquet',
      'Fresh Garden Bouquet',
      'Sunshine Flower Bouquet',
      'Premium Birthday Bouquet',
      'Pink Rose Bouquet',
      'Colorful Gerbera Bouquet',
      'Mixed Flower Bouquet',
    ],
    [
      '₹399',
      '₹499',
      '₹549',
      '₹449',
      '₹379',
      '₹349',
      '₹429',
      '₹699',
    ],
    birthdayImages,
  );

  // ==================== ANNIVERSARY FLOWERS ====================

  List<OccasionFlower> get anniversaryFlowers => createFlowers(
    [
      'Classic Red Rose Bouquet',
      'Elegant Mixed Bouquet',
      'Pink Tulip Love Bouquet',
      'White Rose Elegance',
      'Romantic Pink Roses',
      'Garden Love Bouquet',
      'Sweetheart Flower Bouquet',
      'Premium Anniversary Bouquet',
    ],
    [
      '₹599',
      '₹699',
      '₹649',
      '₹549',
      '₹749',
      '₹499',
      '₹629',
      '₹899',
    ],
    anniversaryImages,
  );

  // ==================== CELEBRATION FLOWERS ====================

  List<OccasionFlower> get celebrationFlowers => createFlowers(
    [
      'Bright Rose Bouquet',
      'Colorful Celebration Mix',
      'Tulip Celebration Bouquet',
      'White Bloom Bouquet',
      'Pink Party Flowers',
      'Fresh Garden Flowers',
      'Yellow Celebration Bouquet',
      'Premium Celebration Flowers',
    ],
    [
      '₹399',
      '₹499',
      '₹549',
      '₹449',
      '₹599',
      '₹349',
      '₹429',
      '₹699',
    ],
    celebrationImages,
  );

  // ==================== JUST BECAUSE FLOWERS ====================

  List<OccasionFlower> get justBecauseFlowers => createFlowers(
    [
      'Sweet Pink Roses',
      'Mixed Flower Surprise',
      'Tulip Surprise Bouquet',
      'White Flower Gift',
      'Pink Love Flowers',
      'Simple Garden Bouquet',
      'Sunny Day Bouquet',
      'Special Surprise Bouquet',
    ],
    [
      '₹399',
      '₹499',
      '₹549',
      '₹449',
      '₹599',
      '₹349',
      '₹429',
      '₹699',
    ],
    justBecauseImages,
  );

  // ==================== SELECT OCCASION FLOWERS ====================

  List<OccasionFlower> get selectedFlowers {
    final normalizedOccasion = occasion
        .toLowerCase()
        .trim()
        .replaceAll('-', ' ')
        .replaceAll('_', ' ');

    switch (normalizedOccasion) {
      case 'birthday':
      case 'birthdays':
        return birthdayFlowers;

      case 'anniversary':
      case 'anniversaries':
        return anniversaryFlowers;

      case 'celebration':
      case 'celebrations':
        return celebrationFlowers;

      case 'just because':
      case 'justbecause':
        return justBecauseFlowers;

      default:
        return birthdayFlowers;
    }
  }

  // ==================== FLOWER IMAGE ====================

  Widget flowerImage(
      String image, {
        double? height,
      }) {
    if (image.startsWith('assets/')) {
      return Image.asset(
        image,
        width: double.infinity,
        height: height,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            height: height,
            width: double.infinity,
            color: Colors.pink.shade50,
            child: Icon(
              Icons.local_florist,
              color: Colors.pink.shade300,
              size: 45,
            ),
          );
        },
      );
    }

    return Image.network(
      image,
      width: double.infinity,
      height: height,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) {
          return child;
        }

        return Container(
          height: height,
          width: double.infinity,
          color: Colors.pink.shade50,
          child: const Center(
            child: CircularProgressIndicator(
              color: Colors.pink,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          width: double.infinity,
          color: Colors.pink.shade50,
          child: Icon(
            Icons.local_florist,
            color: Colors.pink.shade300,
            size: 45,
          ),
        );
      },
    );
  }

  // ==================== OPEN FULL FLOWER DETAILS PAGE ====================

  void showFlowerDetails(BuildContext context, OccasionFlower flower) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OccasionFlowerDetailPage(flower: flower),
      ),
    );
  }

  // ==================== MAIN PAGE ====================

  @override
  Widget build(BuildContext context) {
    final flowers = selectedFlowers;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.pink,
          ),
        ),
        title: Text(
          occasion,
          style: const TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
            fontSize: 21,
          ),
        ),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final int columns = width >= 1000
              ? 4
              : width >= 650
              ? 3
              : 2;

          return CustomScrollView(
            slivers: [
              // PAGE HEADING

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(15, 12, 15, 6),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$occasion Flowers 🌸',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF333333),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${flowers.length} beautiful bouquets for your special moments',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // FLOWER GRID

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      return flowerCard(context, flowers[index]);
                    },
                    childCount: flowers.length,
                  ),
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: width < 400 ? 0.70 : 0.76,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ==================== FLOWER CARD ====================

  Widget flowerCard(
      BuildContext context,
      OccasionFlower flower,
      ) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => showFlowerDetails(context, flower),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Colors.pink.shade100,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FLOWER IMAGE

              Expanded(
                child: SizedBox(
                  width: double.infinity,
                  child: flowerImage(flower.image),
                ),
              ),

              // FLOWER NAME, RATING, PRICE AND BUTTON

              Padding(
                padding: const EdgeInsets.fromLTRB(8, 7, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      flower.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF333333),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          color: Colors.orange,
                          size: 14,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          flower.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      flower.price,
                      style: const TextStyle(
                        color: Colors.pink,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: double.infinity,
                      height: 30,
                      child: ElevatedButton(
                        onPressed: () {
                          showFlowerDetails(context, flower);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pink,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: const Text(
                          'VIEW FLOWER',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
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

// ==================== FULL FLOWER DETAILS PAGE ====================

class OccasionFlowerDetailPage extends StatelessWidget {
  final OccasionFlower flower;

  const OccasionFlowerDetailPage({
    super.key,
    required this.flower,
  });

  // ==================== ADD FLOWER TO CART ====================
  Future<void> _addToCart(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      messenger.showSnackBar(
        const SnackBar(
          backgroundColor: Colors.pink,
          content: Text('Please login first to add flowers to your cart.'),
        ),
      );
      return;
    }

    final numericPrice = int.tryParse(
      flower.price.replaceAll(RegExp(r'[^0-9]'), ''),
    ) ??
        0;

    // Add this flower to the shared flower list used by the app.
    final matchingFlowers = flowers.where(
          (item) => item.title == flower.name,
    );

    late final Flower cartFlower;
    if (matchingFlowers.isNotEmpty) {
      cartFlower = matchingFlowers.first;
    } else {
      cartFlower = Flower(
        title: flower.name,
        originalPrice: '₹$numericPrice',
        offerPrice: '₹$numericPrice',
        image: flower.image,
        color: Colors.pink,
        rating: flower.rating,
        description:
        'A beautiful ${flower.name.toLowerCase()} for your special occasion.',
      );
      flowers.add(cartFlower);
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(flower.name)
          .set({
        'title': flower.name,
        'price': '₹$numericPrice',
        'originalPrice': '₹$numericPrice',
        'image': flower.image,
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      cartFlower.isInCart = true;
      if (cartFlower.quantity < 1) {
        cartFlower.quantity = 1;
      }

      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: Colors.pink,
          content: Text('${flower.name} added to cart 🛒'),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Could not add to cart: $e'),
        ),
      );
    }
  }

  Widget _buildImage() {
    if (flower.image.startsWith('assets/')) {
      return Image.asset(
        flower.image,
        width: double.infinity,
        height: 260,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
      );
    }

    return Image.network(
      flower.image,
      width: double.infinity,
      height: 260,
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: 260,
          color: Colors.pink.shade50,
          child: const Center(
            child: CircularProgressIndicator(color: Colors.pink),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => _imagePlaceholder(),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 260,
      width: double.infinity,
      color: Colors.pink.shade50,
      child: Icon(Icons.local_florist, size: 70, color: Colors.pink.shade300),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: Colors.pink),
        ),
        title: const Text(
          'Flower Details',
          style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 260,
              color: Colors.white,
              alignment: Alignment.center,
              child: _buildImage(),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flower.name,
                    style: const TextStyle(
                      fontSize: 27,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        flower.price,
                        style: const TextStyle(
                          fontSize: 25,
                          color: Colors.pink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 14),
                      const Icon(Icons.star, color: Colors.orange, size: 20),
                      const SizedBox(width: 5),
                      Text(
                        flower.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    'About this bouquet',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${flower.name} is a beautiful flower arrangement made '
                        'to make your special moments more memorable. It is a '
                        'thoughtful choice for birthdays, anniversaries, celebrations '
                        'and surprise gifts. Its lovely colours and fresh-flower '
                        'style can add warmth and beauty to your home or event. '
                        'Gift this bouquet to show love, care and appreciation to '
                        'someone special.',
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.pink.shade100),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Why you will love it',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
                        SizedBox(height: 12),
                        _DetailBullet(text: 'Beautiful arrangement for special occasions'),
                        _DetailBullet(text: 'A thoughtful gift for friends and family'),
                        _DetailBullet(text: 'Lovely addition to celebrations and decor'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => _addToCart(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'ADD TO CART',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.pink,
                        side: const BorderSide(color: Colors.pink),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('CONTINUE SHOPPING'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailBullet extends StatelessWidget {
  final String text;

  const _DetailBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(width: 9),
          const Icon(Icons.check_circle, color: Colors.pink, size: 19),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}
