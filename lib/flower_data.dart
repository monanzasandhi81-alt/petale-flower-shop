import 'package:flutter/material.dart';

class Flower {
final String title;

// =====================================================
// PRICE
// =====================================================

final String originalPrice;
final String offerPrice;

// Keeps old project code working
// Wherever your old files use flower.price,
// it will now return the OFFER PRICE.
String get price => offerPrice;

// =====================================================
// OTHER DETAILS
// =====================================================

final String image;
final Color color;
final double rating;
final String description;

bool isFavorite;
bool isInCart;
int quantity;

Flower({
required this.title,
required this.originalPrice,
required this.offerPrice,
required this.image,
required this.color,
required this.rating,
required this.description,
this.isFavorite = false,
this.isInCart = false,
this.quantity = 1,
});
}

// =====================================================
// CUSTOM BOUQUET DATA
// =====================================================

class CustomBouquet {
final List<Flower> selectedFlowers;
final String size;
final String wrapping;
final bool greetingCard;
final String message;
final int totalPrice;
final int totalFlowers;

CustomBouquet({
required this.selectedFlowers,
required this.size,
required this.wrapping,
required this.greetingCard,
required this.message,
required this.totalPrice,
required this.totalFlowers,
});
}

// =====================================================
// CURRENT CUSTOM BOUQUET
// =====================================================

CustomBouquet? customBouquet;

// =====================================================
// FLOWER LIST
// =====================================================

final List<Flower> flowers = [

// =====================================================
// RED ROSE
// =====================================================

Flower(
title: "Red Rose",
originalPrice: "₹299",
offerPrice: "₹199",
image: "assets/images/rose.jpg",
color: Colors.red,
rating: 4.8,
description:
"A beautiful and elegant red rose that symbolizes "
    "love, romance, passion and deep affection. Its rich "
    "red petals and classic appearance make it a perfect "
    "choice for expressing heartfelt emotions. This rose "
    "adds beauty, charm and warmth to every special "
    "moment. It is ideal for romantic surprises, "
    "anniversaries, birthdays, Valentine's Day, weddings "
    "and other memorable occasions. Whether you want "
    "to express your love, appreciate someone special, "
    "or make an ordinary day feel extraordinary, this "
    "lovely red rose is a thoughtful gift. Its timeless "
    "beauty makes it suitable for bouquets, home "
    "decoration, celebrations and flower arrangements. "
    "Gift this stunning red rose to make your loved ones "
    "feel special and create beautiful memories together.",
),

// =====================================================
// PINK TULIP
// =====================================================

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

// =====================================================
// WHITE LILY
// =====================================================

Flower(
title: "White Lily",
originalPrice: "₹499",
offerPrice: "₹299",
image: "assets/images/white_lily.jpg",
color: Colors.orange,
rating: 4.7,
description:
"Elegant white lilies with delicate petals and a fresh floral fragrance. Perfect for creating a graceful atmosphere.",
),

// =====================================================
// SUNFLOWER
// =====================================================

Flower(
title: "Sunflower",
originalPrice: "₹249",
offerPrice: "₹149",
image: "assets/images/sunflower_home.jpg",
color: Colors.amber,
rating: 4.9,
description:
"Bright and cheerful sunflowers that bring warmth and happiness. A perfect flower for spreading positive vibes.",
),

// =====================================================
// WHITE ROSE
// =====================================================

  Flower(
    title: "Blue Orchid",
    originalPrice: "₹549",
    offerPrice: "₹329",
    image: "assets/images/blue_orchid.jpg",
    color: Colors.blue,
    rating: 4.8,
    description:
    "Beautiful blue orchids with an elegant and graceful appearance. Perfect for special occasions and thoughtful gifts.",
  ),
// =====================================================
// PINK ROSE
// =====================================================

Flower(
title: "Hibiscus",
originalPrice: "₹399",
offerPrice: "₹229",
image: "assets/images/hibiscus.jpg",
color: Colors.pink,
rating: 4.7,
description:
"Beautiful pink roses with soft petals and a charming appearance. Perfect for thoughtful gifts and celebrations.",
),

// =====================================================
// DAHILA
// =====================================================

  Flower(
    title: "Dahila",
    originalPrice: "₹599",
    offerPrice: "₹349",
    image: "assets/images/dahila.jpg",
    color: Colors.pink,
    rating: 4.8,
    description:
    "Beautiful dahlias with layered petals and a rich, elegant appearance. Perfect for bouquets, decorations and special occasions.",
  ),


// =====================================================
// LAVENDER
// =====================================================

Flower(
title: "Lavender",
originalPrice: "₹449",
offerPrice: "₹269",
image: "assets/images/lavender.jpg",
color: Colors.deepPurple,
rating: 4.6,
description:
"Delicate lavender flowers with a calming and beautiful appearance. Great for creating a peaceful atmosphere.",
),

// =====================================================
// DAISY
// =====================================================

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

// =====================================================
// CHRYSANTHEMUM
// =====================================================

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

// =====================================================
// PINK CARNATION
// =====================================================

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

// =====================================================
// PINK PEONY
// =====================================================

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
];
