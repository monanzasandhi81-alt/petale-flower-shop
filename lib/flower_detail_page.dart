import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'flower_data.dart';

class FlowerDetailPage extends StatefulWidget {
  final String title;
  final String price;
  final String image;

  const FlowerDetailPage({
    super.key,
    required this.title,
    required this.price,
    required this.image,
  });

  @override
  State<FlowerDetailPage> createState() => _FlowerDetailPageState();
}

class _FlowerDetailPageState extends State<FlowerDetailPage> {
  late PageController _pageController;

  late Flower currentFlower;

  int currentIndex = 0;
  int quantity = 1;

  @override
  void initState() {
    super.initState();

    currentFlower = flowers.firstWhere(
          (flower) => flower.title == widget.title,
      orElse: () => flowers.first,
    );

    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // ============================================================
  // FLOWER VARIANTS
  // ============================================================

  List<Flower> get flowerVariants {
    final title = currentFlower.title.toLowerCase();

    // ==========================================================
    // ROSES
    // ==========================================================

    if (title.contains("rose")) {
      return [
        Flower(
          title: "Red Rose",
          originalPrice: "₹299",
          offerPrice: "₹199",
          image: "assets/images/rose.jpg",
          color: Colors.red,
          rating: 4.8,
          description:
          "A classic red rose with a rich fragrance and beautiful petals. Perfect for expressing love, care and affection.",
        ),

        Flower(
          title: "White Rose",
          originalPrice: "₹349",
          offerPrice: "₹219",
          image: "assets/images/white rose.jpg",
          color: Colors.white,
          rating: 4.5,
          description:
          "Pure white roses with a timeless and elegant appearance. Ideal for peaceful, graceful and meaningful occasions.",
        ),

        Flower(
          title: "Pink Rose",
          originalPrice: "₹399",
          offerPrice: "₹229",
          image: "assets/images/pink rose.jpg",
          color: Colors.pink,
          rating: 4.7,
          description:
          "Beautiful pink roses with soft petals and a charming appearance. Perfect for thoughtful gifts and celebrations.",
        ),
      ];
    }

    // ==========================================================
// TULIPS
// ==========================================================

    if (title.contains("tulip")) {
      return [
        Flower(
          title: "Pink Tulip",
          originalPrice: "₹399",
          offerPrice: "₹249",
          image: "assets/images/tulip.jpg",
          color: Colors.pink,
          rating: 4.6,
          description:
          "Soft pink tulips with an elegant and cheerful appearance. A beautiful choice for birthdays and special moments.",
        ),

        Flower(
          title: "Red Tulip",
          originalPrice: "₹429",
          offerPrice: "₹269",
          image: "assets/images/red_tulip.jpg",
          color: Colors.red,
          rating: 4.8,
          description:
          "Beautiful red tulips with vibrant petals and a charming appearance. Perfect for special occasions.",
        ),

        Flower(
          title: "Purple Tulip",
          originalPrice: "₹449",
          offerPrice: "₹279",
          image: "assets/images/purple_tulip.jpg",
          color: Colors.purple,
          rating: 4.7,
          description:
          "Elegant purple tulips with rich colour and graceful petals. Perfect for thoughtful gifts.",
        ),
      ];
    }

    // ==========================================================
    // LILIES
    // ==========================================================

    if (title.contains("lily")) {
      return [
        Flower(
          title: "White Lily",
          originalPrice: "₹499",
          offerPrice: "₹299",
          image: "assets/images/white_lily.jpg",
          color: Colors.white,
          rating: 4.7,
          description:
          "Elegant white lilies with delicate petals and a fresh floral fragrance. Perfect for creating a graceful atmosphere.",
        ),

        Flower(
          title: "Pink Lily",
          originalPrice: "₹549",
          offerPrice: "₹329",
          image: "assets/images/pink_lily.jpg",
          color: Colors.pink,
          rating: 4.8,
          description:
          "Beautiful pink lilies with soft petals and a charming appearance. Perfect for gifts and special occasions.",
        ),

        Flower(
          title: "Orange Lily",
          originalPrice: "₹529",
          offerPrice: "₹319",
          image: "assets/images/orange_lily.jpg",
          color: Colors.orange,
          rating: 4.7,
          description:
          "Bright orange lilies with vibrant petals. A cheerful choice for celebrations and beautiful floral arrangements.",
        ),
      ];
    }
    // ==========================================================
    // SUNFLOWERS
    // ==========================================================

    if (title.contains("sunflower")) {
      return [
        Flower(
          title: "Yellow Sunflower",
          originalPrice: "₹249",
          offerPrice: "₹149",
          image: "assets/images/sunflower.jpg",
          color: Colors.amber,
          rating: 4.9,
          description:
          "Bright and cheerful yellow sunflowers that bring warmth and happiness. Perfect for spreading positive vibes.",
        ),

        Flower(
          title: "Red Sunflower",
          originalPrice: "₹299",
          offerPrice: "₹179",
          image: "assets/images/red_sunflower.jpg",
          color: Colors.red,
          rating: 4.7,
          description:
          "Beautiful red sunflowers with vibrant petals. A unique and attractive choice for special gifts.",
        ),

        Flower(
          title: "White Sunflower",
          originalPrice: "₹329",
          offerPrice: "₹199",
          image: "assets/images/white_sunflower.jpg",
          color: Colors.white,
          rating: 4.8,
          description:
          "Elegant white sunflowers with a soft and graceful appearance. Perfect for beautiful bouquets and special occasions.",
        ),
      ];
    }
    // ==========================================================
    // ORCHIDS
    // ==========================================================

    if (title.contains("orchid")) {
      return [
        Flower(
          title: "Purple Orchid",
          originalPrice: "₹599",
          offerPrice: "₹349",
          image: "assets/images/blue_orchid.jpg",
          color: Colors.purple,
          rating: 4.8,
          description:
          "Sophisticated purple orchids that add a luxurious and elegant touch to any room or special occasion.",
        ),

        Flower(
          title: "Pink Orchid",
          originalPrice: "₹649",
          offerPrice: "₹379",
          image: "assets/images/pink_orchid.jpg",
          color: Colors.pink,
          rating: 4.7,
          description:
          "Beautiful pink orchids with soft petals and an elegant appearance. Perfect for gifts and special occasions.",
        ),

        Flower(
          title: "White Orchid",
          originalPrice: "₹699",
          offerPrice: "₹399",
          image: "assets/images/white_orchid.jpg",
          color: Colors.white,
          rating: 4.8,
          description:
          "Elegant white orchids with graceful petals and a pure, sophisticated appearance. Perfect for special occasions.",
        ),
      ];
    }

    // ==========================================================
    // HIBISCUS
    // ==========================================================

    if (title.contains("hibiscus")) {
      return [
        Flower(
          title: "Hibiscus",
          originalPrice: "₹399",
          offerPrice: "₹229",
          image: "assets/images/hibiscus.jpg",
          color: Colors.red,
          rating: 4.7,
          description:
          "Beautiful hibiscus flowers with vibrant petals and a fresh natural appearance. Perfect for gifts, decorations and special occasions.",
        ),

        Flower(
          title: "Pink Hibiscus",
          originalPrice: "₹429",
          offerPrice: "₹249",
          image: "assets/images/pink_hibiscus.jpg",
          color: Colors.pink,
          rating: 4.6,
          description:
          "Lovely pink hibiscus flowers with soft vibrant petals. Perfect for beautiful decorations and special occasions.",
        ),

        Flower(
          title: "Yellow Hibiscus",
          originalPrice: "₹449",
          offerPrice: "₹269",
          image: "assets/images/yellow_hibiscus.jpg",
          color: Colors.yellow,
          rating: 4.7,
          description:
          "Bright yellow hibiscus flowers with cheerful petals. A beautiful choice for gifts and floral arrangements.",
        ),
      ];
    }

    // ==========================================================
    // DAHLIA
    // ==========================================================


    if (title.contains("dahlia") || title.contains("dahila")) {
      return [
        Flower(
          title: "Dahlia",
          originalPrice: "₹599",
          offerPrice: "₹349",
          image: "assets/images/dahila.jpg",
          color: Colors.purple,
          rating: 4.8,
          description:
          "Beautiful dahlias with layered petals and a rich, elegant appearance. Perfect for bouquets, decorations and special occasions.",
        ),

        Flower(
          title: "Red Dahlia",
          originalPrice: "₹649",
          offerPrice: "₹379",
          image: "assets/images/red_dahlia.jpg",
          color: Colors.red,
          rating: 4.7,
          description:
          "Stunning red dahlias with vibrant layered petals. Perfect for beautiful bouquets and special occasions.",
        ),

        Flower(
          title: "White Dahlia",
          originalPrice: "₹699",
          offerPrice: "₹399",
          image: "assets/images/white_dahlia.jpg",
          color: Colors.white,
          rating: 4.8,
          description:
          "Elegant white dahlias with soft layered petals and a graceful appearance. Perfect for special occasions.",
        ),
      ];
    }

    // ==========================================================
    // LAVENDER
    // ==========================================================

    if (title.contains("lavender")) {
      return [
        Flower(
          title: "Lavender",
          originalPrice: "₹449",
          offerPrice: "₹269",
          image: "assets/images/lavender.jpg",
          color: Colors.deepPurple,
          rating: 4.6,
          description:
          "Delicate lavender flowers with a calming appearance and beautiful purple colour. Perfect for creating a peaceful atmosphere.",
        ),

        Flower(
          title: "Pink Lavender",
          originalPrice: "₹479",
          offerPrice: "₹289",
          image: "assets/images/pink_lavender.jpg",
          color: Colors.pink,
          rating: 4.7,
          description:
          "Beautiful pink lavender flowers with soft petals and a charming appearance. Perfect for gifts and elegant decorations.",
        ),

        Flower(
          title: "White Lavender",
          originalPrice: "₹499",
          offerPrice: "₹299",
          image: "assets/images/white_lavender.jpg",
          color: Colors.white,
          rating: 4.8,
          description:
          "Elegant white lavender flowers with a soft and graceful appearance. Perfect for peaceful decorations and special occasions.",
        ),
      ];
    }

    // ==========================================================
    // DAISIES
    // ==========================================================

    if (title.contains("daisy")) {
      return [
        Flower(
          title: "Daisy",
          originalPrice: "₹299",
          offerPrice: "₹159",
          image: "assets/images/daisy.jpg",
          color: Colors.yellow,
          rating: 4.4,
          description:
          "Fresh and cheerful daisies with a simple natural beauty. A lovely choice for brightening someone's day.",
        ),

        Flower(
          title: "Pink Daisy",
          originalPrice: "₹329",
          offerPrice: "₹179",
          image: "assets/images/pink_daisy.jpg",
          color: Colors.pink,
          rating: 4.6,
          description:
          "Beautiful pink daisies with soft petals and a charming appearance. Perfect for gifts and cheerful decorations.",
        ),

        Flower(
          title: "Yellow Daisy",
          originalPrice: "₹349",
          offerPrice: "₹189",
          image: "assets/images/yellow_daisy.jpg",
          color: Colors.amber,
          rating: 4.7,
          description:
          "Bright yellow daisies with cheerful petals and a fresh appearance. Perfect for bouquets and special occasions.",
        ),
      ];
    }

    // ==========================================================
    // CHRYSANTHEMUM
    // ==========================================================

    if (title.contains("chrysanthemum")) {
      return [
        Flower(
          title: "Chrysanthemum",
          originalPrice: "₹379",
          offerPrice: "₹199",
          image: "assets/images/chrysanthemumm.jpg",
          color: Colors.orange,
          rating: 4.5,
          description:
          "Vibrant chrysanthemums with full layered petals. They make beautiful arrangements for celebrations and gifts.",
        ),

        Flower(
          title: "White Chrysanthemum",
          originalPrice: "₹429",
          offerPrice: "₹249",
          image: "assets/images/white_chrysanthemum.jpg",
          color: Colors.white,
          rating: 4.7,
          description:
          "Elegant white chrysanthemums with full layered petals and a graceful appearance. Perfect for bouquets and special occasions.",
        ),

        Flower(
          title: "Pink Chrysanthemum",
          originalPrice: "₹449",
          offerPrice: "₹269",
          image: "assets/images/pink_chrysanthemum.jpg",
          color: Colors.pink,
          rating: 4.6,
          description:
          "Beautiful pink chrysanthemums with soft layered petals. A lovely choice for thoughtful gifts and floral arrangements.",
        ),
      ];
    }

    // ==========================================================
    // CARNATIONS
    // ==========================================================

    if (title.contains("carnation")) {
      return [
        Flower(
          title: "Pink Carnation",
          originalPrice: "₹429",
          offerPrice: "₹239",
          image: "assets/images/pink carnation.jpg",
          color: Colors.pinkAccent,
          rating: 4.7,
          description:
          "Pretty pink carnations with soft layered petals and a sweet appearance. Perfect for thoughtful floral gifts.",
        ),
        Flower(
          title: "Red Carnation",
          originalPrice: "₹449",
          offerPrice: "₹259",
          image: "assets/images/red carnation.jpg",
          color: Colors.red,
          rating: 4.8,
          description:
          "Beautiful red carnations with rich colour and layered petals. Perfect for meaningful floral gifts.",
        ),
        Flower(
          title: "White Carnation",
          originalPrice: "₹469",
          offerPrice: "₹279",
          image: "assets/images/white carnation.jpg",
          color: Colors.white,
          rating: 4.6,
          description:
          "Elegant white carnations with delicate layered petals. A graceful choice for special occasions.",
        ),
      ];
    }

    // ==========================================================
    // PEONIES
    // ==========================================================

    if (title.contains("peony")) {
      return [
        Flower(
          title: "Pink Peony",
          originalPrice: "₹649",
          offerPrice: "₹399",
          image: "assets/images/peony.jpg",
          color: Colors.pink,
          rating: 4.9,
          description:
          "Luxurious pink peonies with lush layers of petals. A premium choice for elegant bouquets and celebrations.",
        ),
        Flower(
          title: "White Peony",
          originalPrice: "₹699",
          offerPrice: "₹429",
          image: "assets/images/white peony.jpg",
          color: Colors.white,
          rating: 4.8,
          description:
          "Elegant white peonies with soft layered petals. Perfect for graceful and premium floral arrangements.",
        ),
        Flower(
          title: "Red Peony",
          originalPrice: "₹729",
          offerPrice: "₹449",
          image: "assets/images/red peony.jpg",
          color: Colors.red,
          rating: 4.9,
          description:
          "Rich red peonies with luxurious layered petals. A beautiful premium choice for special celebrations.",
        ),
      ];
    }

    return [currentFlower];
  }

  // ============================================================
  // CHANGE FLOWER AFTER SWIPE
  // ============================================================

  void changeFlower(int index) {
    final variants = flowerVariants;

    if (index < 0 || index >= variants.length) return;

    setState(() {
      currentIndex = index;
      currentFlower = variants[index];
      quantity = 1;
    });
  }

  // ============================================================
  // PRICE
  // ============================================================

  int get priceValue {
    return int.tryParse(
      currentFlower.offerPrice.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ),
    ) ??
        0;
  }

  int get originalPriceValue {
    return int.tryParse(
      currentFlower.originalPrice.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ),
    ) ??
        0;
  }

  int get totalPrice {
    return priceValue * quantity;
  }

  int get discountPercentage {
    if (originalPriceValue == 0) return 0;

    return (((originalPriceValue - priceValue) /
        originalPriceValue) *
        100)
        .round();
  }

  // ============================================================
  // FAVORITE
  // ============================================================

  void toggleFavorite() {
    setState(() {
      currentFlower.isFavorite = !currentFlower.isFavorite;
    });
  }

  // ============================================================
  // ADD TO CART
  // ============================================================

  Future<void> addToCart() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please login first"),
        ),
      );
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection("users")
          .doc(user.uid)
          .collection("cart")
          .doc(currentFlower.title)
          .set({
        "title": currentFlower.title,
        "price": currentFlower.offerPrice,
        "originalPrice": currentFlower.originalPrice,
        "image": currentFlower.image,
        "quantity": quantity,
        "addedAt": FieldValue.serverTimestamp(),
      });

      setState(() {
        currentFlower.isInCart = true;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${currentFlower.title} added to cart",
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Could not add to cart: $e"),
        ),
      );
    }
  }

  // ============================================================
  // BEST FOR
  // ============================================================

  String get bestFor {
    final title = currentFlower.title.toLowerCase();

    if (title.contains("rose")) {
      return "Love, Anniversary & Romantic Gifts";
    }

    if (title.contains("tulip")) {
      return "Birthday, Friendship & Cheerful Gifts";
    }

    if (title.contains("lily")) {
      return "Home Decor & Elegant Occasions";
    }

    if (title.contains("sunflower")) {
      return "Birthday, Friendship & Happy Moments";
    }

    if (title.contains("orchid")) {
      return "Premium Gifts & Elegant Occasions";
    }

    if (title.contains("lavender")) {
      return "Relaxation, Home Decor & Self Care";
    }

    if (title.contains("daisy")) {
      return "Birthday, Friendship & Cheerful Moments";
    }

    if (title.contains("chrysanthemum")) {
      return "Celebrations & Floral Decorations";
    }

    if (title.contains("carnation")) {
      return "Love, Appreciation & Thoughtful Gifts";
    }

    if (title.contains("peony")) {
      return "Luxury Gifts & Special Celebrations";
    }

    return "Special Occasions & Gifts";
  }

  // ============================================================
  // OCCASION
  // ============================================================

  String get occasion {
    final title = currentFlower.title.toLowerCase();

    if (title.contains("rose")) {
      return "Valentine's Day • Anniversary • Proposal";
    }

    if (title.contains("tulip")) {
      return "Birthday • Friendship Day • Celebration";
    }

    if (title.contains("lily")) {
      return "Wedding • Housewarming • Celebration";
    }

    if (title.contains("sunflower")) {
      return "Birthday • Friendship • Celebration";
    }

    if (title.contains("orchid")) {
      return "Anniversary • Wedding • Premium Gifts";
    }

    if (title.contains("lavender")) {
      return "Relaxation • Home Decor • Wellness";
    }

    if (title.contains("daisy")) {
      return "Birthday • Friendship • Celebration";
    }

    if (title.contains("chrysanthemum")) {
      return "Celebration • Decoration • Festivals";
    }

    if (title.contains("carnation")) {
      return "Appreciation • Birthday • Special Gifts";
    }

    if (title.contains("peony")) {
      return "Wedding • Anniversary • Luxury Gifts";
    }

    return "Birthday • Celebration • Special Moments";
  }

  // ============================================================
  // FLOWER IMAGE
  // ============================================================

  Widget flowerImage(Flower flower) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.grey.shade100,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Image.asset(
            flower.image,
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.local_florist,
                  size: 40,
                  color: Colors.grey,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  // ============================================================
  // QUANTITY BUTTON
  // ============================================================

  Widget quantityButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.shade300,
          ),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          icon,
          size: 20,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final variants = flowerVariants;

    return Scaffold(
      backgroundColor: Colors.white,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          "Flower Details",
          style: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),

      // ========================================================
      // BODY
      // ========================================================

      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ==================================================
            // SWIPEABLE IMAGE
            // SAME SIZE / RATIO AS COLLECTION PAGE
            // ==================================================

            Center(
              child: SizedBox(
                width: 550,
                height: 550,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: variants.length,
                  onPageChanged: changeFlower,
                  physics: const PageScrollPhysics(),

                  itemBuilder: (context, index) {
                    return flowerImage(
                      variants[index],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ==================================================
            // PAGE INDICATOR
            // ==================================================

            if (variants.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  variants.length,
                      (index) {
                    final selected = index == currentIndex;

                    return AnimatedContainer(
                      duration: const Duration(
                        milliseconds: 200,
                      ),
                      margin: const EdgeInsets.symmetric(
                        horizontal: 4,
                      ),
                      width: selected ? 22 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: selected
                            ? Colors.pink
                            : Colors.grey.shade300,
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                    );
                  },
                ),
              ),

            const SizedBox(height: 22),

            // ==================================================
            // DETAILS
            // ==================================================

            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // TITLE + FAVORITE
                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          currentFlower.title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(width: 10),

                      GestureDetector(
                        onTap: toggleFavorite,
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.pink.shade50,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            currentFlower.isFavorite
                                ? Icons.favorite
                                : Icons.favorite_border,
                            color: Colors.pink,
                            size: 25,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // RATING
                  Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: Colors.amber,
                        size: 21,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        currentFlower.rating.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Excellent",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // PRICE
                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.center,
                    children: [
                      Text(
                        currentFlower.offerPrice,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.pink,
                        ),
                      ),

                      const SizedBox(width: 12),

                      Text(
                        currentFlower.originalPrice,
                        style: TextStyle(
                          fontSize: 17,
                          color: Colors.grey.shade500,
                          decoration:
                          TextDecoration.lineThrough,
                        ),
                      ),

                      const SizedBox(width: 10),

                      if (discountPercentage > 0)
                        Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius:
                            BorderRadius.circular(6),
                          ),
                          child: Text(
                            "$discountPercentage% OFF",
                            style: TextStyle(
                              color:
                              Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // DESCRIPTION
                  const Text(
                    "Description",
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    currentFlower.description,
                    style: TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.grey.shade700,
                    ),
                  ),

                  const SizedBox(height: 22),

                  // BEST FOR
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.pink.shade50,
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.local_florist,
                          color: Colors.pink,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Best For",
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                bestFor,
                                style: TextStyle(
                                  color:
                                  Colors.grey.shade700,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // OCCASION
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius:
                      BorderRadius.circular(14),
                    ),
                    child: Row(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.celebration_outlined,
                          color: Colors.orange,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Perfect For",
                                style: TextStyle(
                                  fontWeight:
                                  FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                occasion,
                                style: TextStyle(
                                  color:
                                  Colors.grey.shade700,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ==================================================
                  // QUANTITY
                  // ==================================================

                  const Text(
                    "Quantity",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Row(
                    children: [
                      quantityButton(
                        icon: Icons.remove,
                        onTap: () {
                          if (quantity > 1) {
                            setState(() {
                              quantity--;
                            });
                          }
                        },
                      ),

                      Container(
                        width: 55,
                        alignment: Alignment.center,
                        child: Text(
                          quantity.toString(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      quantityButton(
                        icon: Icons.add,
                        onTap: () {
                          setState(() {
                            quantity++;
                          });
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ==================================================
                  // ADD TO CART
                  // ==================================================

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: addToCart,
                      icon: Icon(
                        currentFlower.isInCart
                            ? Icons.check
                            : Icons.shopping_cart_outlined,
                      ),
                      label: Text(
                        currentFlower.isInCart
                            ? "Added to Cart"
                            : "Add to Cart • ₹$totalPrice",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.pink,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // ==================================================
                  // SWIPE INFORMATION
                  // ==================================================

                  if (variants.length > 1)
                    Center(
                      child: Text(
                        "← Swipe the image to see more varieties →",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 13,
                        ),
                      ),
                    ),

                  const SizedBox(height: 35),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}