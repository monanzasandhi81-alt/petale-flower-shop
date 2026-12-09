import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'flower_data.dart';
import 'flower_detail_page.dart';
import 'cart_page.dart';

class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});

  @override
  State<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends State<FavoritePage> {
  bool isLoading = true;

  // =====================================================
  // FAVORITE FLOWERS
  // =====================================================

  List<Flower> get favoriteFlowers {
    return flowers.where((flower) => flower.isFavorite).toList();
  }

  // =====================================================
  // LOAD FAVORITES FROM FIREBASE
  // =====================================================

  Future<void> loadFavoritesFromFirebase() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .get();

      // First reset local favorites
      for (final flower in flowers) {
        flower.isFavorite = false;
      }

      // Mark Firebase favorites as favorite
      for (final doc in snapshot.docs) {
        final data = doc.data();

        final String title =
            data['title']?.toString() ?? '';

        for (final flower in flowers) {
          if (flower.title == title) {
            flower.isFavorite = true;
          }
        }
      }

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }

      debugPrint("Firebase Favorites Loaded");
      debugPrint("Total Favorites: ${snapshot.docs.length}");
    } on FirebaseException catch (e) {
      debugPrint(
        "Firebase Favorites Error: ${e.code}",
      );

      if (mounted) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(
              "Firebase Error: ${e.code}",
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint(
        "Favorites Loading Error: $e",
      );

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // =====================================================
  // INIT STATE
  // =====================================================

  @override
  void initState() {
    super.initState();

    loadFavoritesFromFirebase();
  }

  // =====================================================
  // ADD TO CART
  // =====================================================

  void addToCart(Flower flower) {
    setState(() {
      flower.isInCart = true;
      flower.quantity = 1;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.pink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        content: Text(
          "${flower.title} added to cart 🛒",
        ),
      ),
    );
  }

  // =====================================================
  // REMOVE FAVORITE
  // =====================================================

  Future<void> removeFavorite(Flower flower) async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('favorites')
          .doc(flower.title)
          .delete();

      setState(() {
        flower.isFavorite = false;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.pink,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Text(
            "${flower.title} removed from favorites",
          ),
        ),
      );

      debugPrint(
        "${flower.title} removed from Firebase favorites",
      );
    } on FirebaseException catch (e) {
      debugPrint(
        "Remove Favorite Firebase Error: ${e.code}",
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Firebase Error: ${e.code}",
          ),
        ),
      );
    } catch (e) {
      debugPrint(
        "Remove Favorite Error: $e",
      );
    }
  }

  // =====================================================
  // OPEN FLOWER
  // =====================================================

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

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final favorites = favoriteFlowers;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),

      // =====================================================
      // APP BAR
      // =====================================================

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.pink,
          ),
        ),

        title: const Text(
          "My Favorites",
          style: TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),

        centerTitle: true,

        actions: [
          Padding(
            padding: const EdgeInsets.only(
              right: 15,
            ),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${favorites.length}",
                  style: const TextStyle(
                    color: Colors.pink,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),

      // =====================================================
      // BODY
      // =====================================================

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: Colors.pink,
        ),
      )
          : favorites.isEmpty
          ? _emptyFavorites()
          : SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [

            // =========================================
            // HEADER
            // =========================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink
                        .withOpacity(0.06),
                    blurRadius: 10,
                    offset:
                    const Offset(0, 4),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  Row(
                    children: [

                      Icon(
                        Icons.favorite,
                        color: Colors.pink,
                        size: 24,
                      ),

                      SizedBox(width: 8),

                      Text(
                        "Your Favorite Flowers",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 5),

                  Text(
                    "Your favorite blooms, "
                        "all in one place.",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 18),

            // =========================================
            // FLOWER GRID
            // =========================================

            GridView.builder(
              shrinkWrap: true,
              physics:
              const NeverScrollableScrollPhysics(),

              itemCount: favorites.length,

              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72,
              ),

              itemBuilder:
                  (context, index) {
                final flower =
                favorites[index];

                return _favoriteCard(
                  flower,
                );
              },
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),

      // =====================================================
      // BOTTOM NAVIGATION
      // =====================================================

      bottomNavigationBar:
      BottomNavigationBar(
        currentIndex: 1,
        iconSize: 30,
        selectedFontSize: 16,
        unselectedFontSize: 14,

        selectedItemColor: Colors.pink,
        unselectedItemColor: Colors.grey,

        type: BottomNavigationBarType.fixed,

        onTap: (index) {

          if (index == 0) {
            Navigator.pop(context);
          }

          if (index == 1) {
            return;
          }

          if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                const CartPage(),
              ),
            );
          }

          if (index == 3) {
            Navigator.pop(context);
          }
        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(
              Icons.home_outlined,
            ),
            activeIcon: Icon(
              Icons.home,
            ),
            label: "Home",
          ),

          BottomNavigationBarItem(
            icon: Icon(
              Icons.favorite_border,
            ),
            activeIcon: Icon(
              Icons.favorite,
            ),
            label: "Favorite",
          ),

          BottomNavigationBarItem(
            icon: Icon(
              Icons.shopping_bag_outlined,
            ),
            activeIcon: Icon(
              Icons.shopping_bag,
            ),
            label: "Cart",
          ),

          BottomNavigationBarItem(
            icon: Icon(
              Icons.person_outline,
            ),
            activeIcon: Icon(
              Icons.person,
            ),
            label: "Profile",
          ),
        ],
      ),
    );
  }

  // =====================================================
  // FAVORITE CARD
  // =====================================================

  Widget _favoriteCard(Flower flower) {
    return InkWell(
      onTap: () {
        openFlower(flower);
      },

      borderRadius: BorderRadius.circular(16),

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(16),

          boxShadow: [
            BoxShadow(
              color: Colors.pink
                  .withOpacity(0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),

        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            // =========================================
            // FLOWER IMAGE
            // =========================================

            Expanded(
              flex: 8,

              child: Stack(
                children: [

                  ClipRRect(
                    borderRadius:
                    const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),

                    child: SizedBox(
                      width: double.infinity,

                      child: Image.asset(
                        flower.image,
                        fit: BoxFit.contain,

                        errorBuilder:
                            (
                            context,
                            error,
                            stackTrace,
                            ) {
                          return Container(
                            color: flower.color
                                .withOpacity(0.12),

                            child: Center(
                              child: Icon(
                                Icons.local_florist,
                                color: flower.color,
                                size: 42,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  // =======================================
                  // FAVORITE BUTTON
                  // =======================================

                  Positioned(
                    top: 7,
                    right: 7,

                    child: Container(
                      height: 32,
                      width: 32,

                      decoration: BoxDecoration(
                        color: Colors.white
                            .withOpacity(0.94),
                        shape: BoxShape.circle,
                      ),

                      child: IconButton(
                        padding: EdgeInsets.zero,

                        onPressed: () {
                          removeFavorite(flower);
                        },

                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.pink,
                          size: 17,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // =========================================
            // DETAILS
            // =========================================

            Expanded(
              flex: 2,

              child: Padding(
                padding:
                const EdgeInsets.fromLTRB(
                  9,
                  6,
                  9,
                  7,
                ),

                child: Row(
                  children: [

                    // NAME + RATING
                    Expanded(
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.center,

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Text(
                            flower.title,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,

                            style:
                            const TextStyle(
                              fontSize: 14,
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 2),

                          Row(
                            children: [

                              const Icon(
                                Icons.star,
                                color:
                                Colors.orange,
                                size: 13,
                              ),

                              const SizedBox(width: 2),

                              const Text(
                                "4.8",
                                style:
                                TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 5),

                    // PRICE
                    Text(
                      flower.price,
                      style:
                      const TextStyle(
                        color: Colors.pink,
                        fontSize: 14,
                        fontWeight:
                        FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // EMPTY FAVORITES
  // =====================================================

  Widget _emptyFavorites() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),

        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,

          children: [

            Container(
              height: 110,
              width: 110,

              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,

                boxShadow: [
                  BoxShadow(
                    color: Colors.pink
                        .withOpacity(0.10),
                    blurRadius: 16,
                    offset:
                    const Offset(0, 6),
                  ),
                ],
              ),

              child: const Icon(
                Icons.favorite_border,
                size: 60,
                color: Colors.pink,
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              "No Favorites Yet",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              "Save your favorite flowers here "
                  "and find them easily later.",
              textAlign: TextAlign.center,

              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 22),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },

              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 25,
                  vertical: 12,
                ),

                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(30),
                ),
              ),

              child: const Text(
                "EXPLORE FLOWERS",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}