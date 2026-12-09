
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'flower_detail_page.dart';
import 'signup_page.dart';
import 'login_page.dart';
import 'favorite_page.dart' as fav;
import 'cart_page.dart';
import 'profile_page.dart';
import 'flower_data.dart';
import 'custom_bouquet_page.dart';
import 'occasion_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    loadFavoritesFromFirebase();
  }

  // NAVIGATION

  void openCollection() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HomeCollectionPage(),
      ),
    );
  }

  void openBouquet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CustomBouquetPage(),
      ),
    );
  }

  void openFlower(int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FlowerDetailPage(
          title: flowers[index].title,
          price: flowers[index].price,
          image: flowers[index].image,
        ),
      ),
    );
  }

  void openOccasion(String occasion) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OccasionPage(occasion: occasion),
      ),
    );
  }

  // ADD TO CART - FIREBASE

  Future<void> addToCart(int index) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Please login first to add items to cart'),
        ),
      );
      return;
    }

    final Flower flower = flowers[index];

    try {
      final DocumentReference cartItem = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(flower.title);

      await cartItem.set({
        'title': flower.title,
        'originalPrice': flower.originalPrice,
        'offerPrice': flower.offerPrice,
        'price': flower.price,
        'image': flower.image,
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        flower.isInCart = true;
        flower.quantity = 1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.pink,
          behavior: SnackBarBehavior.floating,
          content: Text('${flower.title} added to cart 🛒'),
          duration: const Duration(seconds: 2),
        ),
      );
    } on FirebaseException catch (e) {
      debugPrint('FIREBASE CART ERROR: ${e.code} - ${e.message}');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Firebase Error: ${e.code}'),
        ),
      );
    } catch (e) {
      debugPrint('CART ERROR: $e');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Error: $e'),
        ),
      );
    }
  }

  // LOAD FAVORITES FROM FIREBASE

  Future<void> loadFavoritesFromFirebase() async {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      for (final flower in flowers) {
        flower.isFavorite = false;
      }

      for (final doc in snapshot.docs) {
        final title = doc.data()['title']?.toString() ?? '';

        for (final flower in flowers) {
          if (flower.title == title) {
            flower.isFavorite = true;
          }
        }
      }

      if (mounted) setState(() {});
    } on FirebaseException catch (e) {
      debugPrint('FIREBASE FAVORITES LOAD ERROR: ${e.code}');
    } catch (e) {
      debugPrint('FAVORITES LOAD ERROR: $e');
    }
  }

  // TOGGLE FAVORITE - FIREBASE

  Future<void> toggleFavorite(int index) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Please login first to add favorites'),
        ),
      );
      return;
    }

    final Flower flower = flowers[index];

    try {
      final DocumentReference favoriteItem = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(flower.title);

      if (flower.isFavorite) {
        await favoriteItem.delete();
      } else {
        await favoriteItem.set({
          'title': flower.title,
          'originalPrice': flower.originalPrice,
          'offerPrice': flower.offerPrice,
          'price': flower.price,
          'image': flower.image,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      setState(() {
        flower.isFavorite = !flower.isFavorite;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.pink,
          behavior: SnackBarBehavior.floating,
          content: Text(
            flower.isFavorite
                ? '${flower.title} added to favorites ❤️'
                : '${flower.title} removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } on FirebaseException catch (e) {
      debugPrint('FIREBASE FAVORITE ERROR: ${e.code} - ${e.message}');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Firebase Error: ${e.code}'),
        ),
      );
    } catch (e) {
      debugPrint('FAVORITE ERROR: $e');

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          content: Text('Error: $e'),
        ),
      );
    }
  }

  // BUILD HOME PAGE

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => const LoginPage(),
              ),
            );
          },
          icon: const Icon(Icons.arrow_back, color: Colors.pink),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            const Text(
              'Pétale',
              style: TextStyle(
                color: Colors.pink,
                fontSize: 30,
                fontWeight: FontWeight.bold,
                fontFamily: 'serif',
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 8,
              width: 8,
              decoration: const BoxDecoration(
                color: Colors.pink,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const LoginPage(),
                ),
              );
            },
            child: const Text(
              'LOGIN',
              style: TextStyle(
                color: Colors.pink,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 5),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SignupPage(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.pink,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                horizontal: 22,
                vertical: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text(
              'SIGN UP',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
          ),
          const SizedBox(width: 18),
        ],
      ),

      body: SingleChildScrollView(
        child: Column(
          children: [
            // HERO BANNER

            Container(
              width: double.infinity,
              height: 560,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/images/banner.jpg'),
                  fit: BoxFit.cover,
                ),
              ),
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.black.withOpacity(0.55),
                      Colors.black.withOpacity(0.15),
                    ],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 50,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 620),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: const Text(
                              'FRESH • BEAUTIFUL • THOUGHTFUL',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Every Bloom',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 56,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'serif',
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Tells a Story',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 48,
                              fontStyle: FontStyle.italic,
                              fontFamily: 'serif',
                              height: 1,
                            ),
                          ),
                          const SizedBox(height: 22),
                          const Text(
                            'Discover elegant flowers and beautiful bouquets '
                                'made to turn ordinary moments into memories.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              ElevatedButton(
                                onPressed: openCollection,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: Colors.pink,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 28,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  'SHOP FLOWERS',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1,
                                  ),
                                ),
                              ),
                              OutlinedButton(
                                onPressed: openBouquet,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.white,
                                  side: const BorderSide(color: Colors.white),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 25,
                                    vertical: 15,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: const Text(
                                  'BUILD YOUR BOUQUET',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // FEATURES

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 32,
              ),
              color: Colors.white,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 65,
                runSpacing: 25,
                children: [
                  featureItem(
                    Icons.local_florist_outlined,
                    'Fresh Flowers',
                    'Carefully selected blooms',
                  ),
                  featureItem(
                    Icons.card_giftcard_outlined,
                    'Beautiful Gifting',
                    'Made for every occasion',
                  ),
                  featureItem(
                    Icons.favorite_border,
                    'Made With Love',
                    'Arranged with care',
                  ),
                  featureItem(
                    Icons.local_shipping_outlined,
                    'Easy Delivery',
                    'Delivered fresh to you',
                  ),
                ],
              ),
            ),

            // INTRODUCTION

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 70,
              ),
              color: const Color(0xFFFFF8FA),
              child: Column(
                children: [
                  const Icon(
                    Icons.local_florist,
                    color: Colors.pink,
                    size: 42,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Flowers that speak without words',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 34,
                      fontStyle: FontStyle.italic,
                      fontFamily: 'serif',
                      color: Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const SizedBox(
                    width: 650,
                    child: Text(
                      'Whether it is a birthday, anniversary, celebration '
                          'or simply a thoughtful gesture, find flowers that '
                          'make every moment special.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey,
                        fontSize: 16,
                        height: 1.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // POPULAR FLOWERS

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 40,
                vertical: 55,
              ),
              color: Colors.white,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Popular Flowers',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Handpicked favorites for every occasion',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: openCollection,
                        child: const Text(
                          'View All →',
                          style: TextStyle(
                            color: Colors.pink,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final count = width > 1000
                          ? 4
                          : width > 700
                          ? 3
                          : 2;

                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: flowers.length < 4 ? flowers.length : 4,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: count,
                          crossAxisSpacing: 18,
                          mainAxisSpacing: 18,
                          childAspectRatio: 0.82,
                        ),
                        itemBuilder: (context, index) {
                          return HomeFlowerCard(
                            flower: flowers[index],
                            onTap: () => openFlower(index),
                            onFavoriteTap: () => toggleFavorite(index),
                            onCartTap: () => addToCart(index),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),

            // CUSTOM BOUQUET SECTION

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 45,
                vertical: 65,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Colors.pink.shade50,
                    Colors.white,
                  ],
                ),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final compact = constraints.maxWidth < 750;

                  return Flex(
                    direction: compact ? Axis.vertical : Axis.horizontal,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      if (!compact) const SizedBox(width: 35),
                      Flexible(
                        flex: compact ? 0 : 1,
                        child: Column(
                          crossAxisAlignment: compact
                              ? CrossAxisAlignment.center
                              : CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Make It Yours 💐',
                              style: TextStyle(
                                color: Colors.pink,
                                fontSize: 34,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'serif',
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Create a bouquet that is uniquely yours.',
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Choose your favorite flowers, size, wrapping '
                                  'and greeting card to create something personal.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: 22),
                            ElevatedButton(
                              onPressed: openBouquet,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.pink,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                  vertical: 15,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: const Text(
                                'CREATE YOUR BOUQUET',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 40, height: 30),
                      Container(
                        height: 180,
                        width: 180,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.pink.withOpacity(0.10),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.local_florist,
                          size: 95,
                          color: Colors.pink,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

            // OCCASIONS

            Container(
              width: double.infinity,
              color: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: 40,
                vertical: 55,
              ),
              child: Column(
                children: [
                  const Text(
                    'Perfect for Every Occasion',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Find the perfect bloom for every beautiful moment.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 30),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 15,
                    runSpacing: 15,
                    children: [
                      occasionCard(Icons.cake_outlined, 'Birthdays'),
                      occasionCard(Icons.favorite_border, 'Anniversaries'),
                      occasionCard(
                        Icons.celebration_outlined,
                        'Celebrations',
                      ),
                      occasionCard(
                        Icons.volunteer_activism_outlined,
                        'Just Because',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // EXPLORE COLLECTION

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 70,
              ),
              color: const Color(0xFFFFF8FA),
              child: Column(
                children: [
                  const Icon(
                    Icons.local_florist,
                    color: Colors.pink,
                    size: 38,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Flowers for every beautiful moment',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontStyle: FontStyle.italic,
                      fontFamily: 'serif',
                      color: Colors.pink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Make someone's day brighter with a beautiful bouquet.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton(
                    onPressed: openCollection,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.pink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 15,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      'EXPLORE COLLECTION',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // FOOTER

            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 30,
                vertical: 38,
              ),
              color: const Color(0xFF21171B),
              child: const Column(
                children: [
                  Text(
                    'Pétale',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'serif',
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Flowers for every beautiful moment',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Made with love 🌸',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),

      // BOTTOM NAVIGATION - FOUR SEPARATE SECTIONS

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                Expanded(
                  child: _buildBottomNavItem(
                    icon: Icons.home_outlined,
                    activeIcon: Icons.home,
                    label: 'Home',
                    selected: true,
                    onTap: () {},
                  ),
                ),
                _buildBottomNavDivider(),
                Expanded(
                  child: _buildBottomNavItem(
                    icon: Icons.favorite_border,
                    activeIcon: Icons.favorite,
                    label: 'Favorite',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const fav.FavoritePage(),
                        ),
                      );
                    },
                  ),
                ),
                _buildBottomNavDivider(),
                Expanded(
                  child: _buildBottomNavItem(
                    icon: Icons.shopping_bag_outlined,
                    activeIcon: Icons.shopping_bag,
                    label: 'Cart',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CartPage(),
                        ),
                      );
                    },
                  ),
                ),
                _buildBottomNavDivider(),
                Expanded(
                  child: _buildBottomNavItem(
                    icon: Icons.person_outline,
                    activeIcon: Icons.person,
                    label: 'Profile',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ProfilePage(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // BOTTOM NAVIGATION ITEM

  Widget _buildBottomNavItem({
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
  }) {
    final Color itemColor = selected ? Colors.pink : Colors.grey.shade600;

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: double.infinity,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? activeIcon : icon,
              color: itemColor,
              size: 23,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: itemColor,
                fontSize: 11,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // VERTICAL DIVIDER BETWEEN NAVIGATION SECTIONS

  Widget _buildBottomNavDivider() {
    return Container(
      width: 1,
      height: 34,
      color: Colors.pink.shade100,
    );
  }

  // FEATURE ITEM

  Widget featureItem(IconData icon, String title, String subtitle) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: Colors.pink.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.pink, size: 24),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // OCCASION CARD

  Widget occasionCard(IconData icon, String title) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => openOccasion(title),
      child: Container(
        width: 180,
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 20,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8FA),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.pink.shade100,
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              height: 55,
              width: 55,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.08),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Icon(icon, color: Colors.pink, size: 30),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF333333),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Explore Flowers →',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.pink,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// HOME FLOWER CARD

class HomeFlowerCard extends StatelessWidget {
  final Flower flower;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;
  final VoidCallback onCartTap;

  const HomeFlowerCard({
    super.key,
    required this.flower,
    required this.onTap,
    required this.onFavoriteTap,
    required this.onCartTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.pink.shade50),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withOpacity(0.08),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    child: SizedBox(
                      width: double.infinity,
                      child: Image.asset(
                        flower.image,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: flower.color.withOpacity(0.12),
                            child: Center(
                              child: Icon(
                                Icons.local_florist,
                                color: flower.color,
                                size: 55,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: Container(
                      height: 38,
                      width: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: onFavoriteTap,
                        icon: Icon(
                          flower.isFavorite
                              ? Icons.favorite
                              : Icons.favorite_border,
                          color: Colors.pink,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    flower.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.orange,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        '4.8',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      Flexible(
                        child: Text(
                          flower.price,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.pink,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 40,
                    child: ElevatedButton.icon(
                      onPressed: onCartTap,
                      icon: const Icon(
                        Icons.shopping_bag_outlined,
                        size: 17,
                      ),
                      label: const Text(
                        'ADD TO CART',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink.shade50,
                        foregroundColor: Colors.pink,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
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
    );
  }
}

// COLLECTION PAGE
// This page is inside home_page.dart, so no CollectionPage import is needed.

class HomeCollectionPage extends StatefulWidget {
  const HomeCollectionPage({super.key});

  @override
  State<HomeCollectionPage> createState() => _HomeCollectionPageState();
}

class _HomeCollectionPageState extends State<HomeCollectionPage> {
  @override
  void initState() {
    super.initState();
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      for (final flower in flowers) {
        flower.isFavorite = false;
      }

      for (final doc in snapshot.docs) {
        final title = doc.data()['title']?.toString() ?? '';

        for (final flower in flowers) {
          if (flower.title == title) {
            flower.isFavorite = true;
          }
        }
      }

      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Collection favorites error: $e');
    }
  }

  void openFlower(Flower flower) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FlowerDetailPage(
          title: flower.title,
          price: flower.price,
          image: flower.image,
        ),
      ),
    );
  }

  Future<void> toggleFavorite(Flower flower) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    try {
      final ref = FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(flower.title);

      if (flower.isFavorite) {
        await ref.delete();
      } else {
        await ref.set({
          'title': flower.title,
          'originalPrice': flower.originalPrice,
          'offerPrice': flower.offerPrice,
          'price': flower.price,
          'image': flower.image,
          'addedAt': FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      setState(() {
        flower.isFavorite = !flower.isFavorite;
      });
    } catch (e) {
      debugPrint('Collection favorite error: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to update favorite')),
      );
    }
  }

  Future<void> addToCart(Flower flower) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login first')),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(flower.title)
          .set({
        'title': flower.title,
        'originalPrice': flower.originalPrice,
        'offerPrice': flower.offerPrice,
        'price': flower.price,
        'image': flower.image,
        'quantity': 1,
        'addedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      setState(() {
        flower.isInCart = true;
        flower.quantity = 1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${flower.title} added to cart 🛒')),
      );
    } catch (e) {
      debugPrint('Collection cart error: $e');
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to add item to cart')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.pink),
        title: const Text(
          'All Flowers',
          style: TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final count = width > 1000
              ? 4
              : width > 650
              ? 3
              : 2;

          return GridView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: flowers.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: count,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.82,
            ),
            itemBuilder: (context, index) {
              final flower = flowers[index];

              return HomeFlowerCard(
                flower: flower,
                onTap: () => openFlower(flower),
                onFavoriteTap: () => toggleFavorite(flower),
                onCartTap: () => addToCart(flower),
              );
            },
          );
        },
      ),
    );
  }
}
