import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'flower_data.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {

  // =====================================================
  // LOAD CART FROM FIREBASE
  // =====================================================

  @override
  void initState() {
    super.initState();
    loadCartFromFirebase();
  }

  Future<void> loadCartFromFirebase() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .get();

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final title = data['title']?.toString() ?? '';

        final quantity =
            (data['quantity'] as num?)?.toInt() ?? 1;

        for (final flower in flowers) {
          if (flower.title == title) {
            flower.isInCart = true;
            flower.quantity = quantity;
          }
        }
      }

      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      debugPrint("Firebase Cart Error: $e");
    }
  }

  // =====================================================
  // CART ITEMS
  // =====================================================

  List<Flower> get cartItems {
    return flowers
        .where((flower) => flower.isInCart)
        .toList();
  }

  // =====================================================
  // TOTAL PRICE
  // =====================================================

  int get totalPrice {
    int total = 0;

    for (final flower in cartItems) {
      final price = int.tryParse(
        flower.price
            .replaceAll("₹", "")
            .replaceAll(",", "")
            .trim(),
      ) ?? 0;

      total += price * flower.quantity;
    }

    return total;
  }

  // =====================================================
  // REMOVE FROM CART
  // =====================================================

  Future<void> removeFromCart(Flower flower) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(flower.title)
          .delete();

      setState(() {
        flower.isInCart = false;
        flower.quantity = 1;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${flower.title} removed from cart",
          ),
          backgroundColor: Colors.pink,
        ),
      );
    } catch (e) {
      debugPrint("Firebase Delete Error: $e");
    }
  }

  // =====================================================
  // UPDATE QUANTITY
  // =====================================================

  Future<void> updateQuantity(
      Flower flower,
      int change,
      ) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return;
    }

    final newQuantity = flower.quantity + change;

    if (newQuantity < 1) {
      return;
    }

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('cart')
          .doc(flower.title)
          .update({
        'quantity': newQuantity,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      setState(() {
        flower.quantity = newQuantity;
      });
    } catch (e) {
      debugPrint("Firebase Quantity Error: $e");
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {

    final items = cartItems;

    // ===================================================
    // EMPTY CART
    // ===================================================

    if (items.isEmpty) {
      return Scaffold(
        backgroundColor: Colors.pink.shade50,

        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,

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
            "My Cart",
            style: TextStyle(
              color: Colors.pink,
              fontWeight: FontWeight.bold,
            ),
          ),

          centerTitle: true,
        ),

        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(30),

            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,

              children: [

                Container(
                  padding:
                  const EdgeInsets.all(30),

                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,

                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink
                            .withOpacity(0.10),

                        blurRadius: 15,

                        offset:
                        const Offset(0, 6),
                      ),
                    ],
                  ),

                  child: const Icon(
                    Icons.shopping_cart_outlined,
                    color: Colors.pink,
                    size: 70,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Your Cart is Empty",

                  style: TextStyle(
                    fontSize: 25,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Add some beautiful flowers to your cart.",

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 25),

                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },

                  style:
                  ElevatedButton.styleFrom(
                    backgroundColor:
                    Colors.pink,

                    foregroundColor:
                    Colors.white,

                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 30,
                      vertical: 14,
                    ),

                    shape:
                    RoundedRectangleBorder(
                      borderRadius:
                      BorderRadius.circular(30),
                    ),
                  ),

                  child: const Text(
                    "CONTINUE SHOPPING",

                    style: TextStyle(
                      fontWeight:
                      FontWeight.bold,

                      letterSpacing: 1,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ===================================================
    // CART WITH ITEMS
    // ===================================================

    return Scaffold(
      backgroundColor: Colors.pink.shade50,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,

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
          "My Cart",
          style: TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,
      ),

      body: Column(
        children: [

          Expanded(
            child: ListView.builder(
              padding:
              const EdgeInsets.all(20),

              itemCount: items.length,

              itemBuilder:
                  (context, index) {

                final flower =
                items[index];

                final price =
                    int.tryParse(
                      flower.price
                          .replaceAll("₹", "")
                          .replaceAll(",", "")
                          .trim(),
                    ) ?? 0;

                final itemTotal =
                    price * flower.quantity;

                return Container(
                  margin:
                  const EdgeInsets.only(
                    bottom: 15,
                  ),

                  padding:
                  const EdgeInsets.all(12),

                  decoration:
                  BoxDecoration(
                    color: Colors.white,

                    borderRadius:
                    BorderRadius.circular(18),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.pink
                            .withOpacity(0.10),

                        blurRadius: 12,

                        offset:
                        const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Row(
                    children: [

                      ClipRRect(
                        borderRadius:
                        BorderRadius.circular(15),

                        child: Image.asset(
                          flower.image,

                          height: 90,
                          width: 90,

                          fit: BoxFit.cover,

                          errorBuilder:
                              (
                              context,
                              error,
                              stackTrace,
                              ) {
                            return Container(
                              height: 90,
                              width: 90,

                              color:
                              Colors.pink.shade50,

                              child: const Icon(
                                Icons.local_florist,

                                color:
                                Colors.pink,

                                size: 45,
                              ),
                            );
                          },
                        ),
                      ),

                      const SizedBox(
                        width: 15,
                      ),

                      Expanded(
                        child: Column(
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
                                fontSize: 18,

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 5,
                            ),

                            Text(
                              flower.price,

                              style:
                              const TextStyle(
                                color: Colors.pink,

                                fontSize: 16,

                                fontWeight:
                                FontWeight.bold,
                              ),
                            ),

                            const SizedBox(
                              height: 10,
                            ),

                            Container(
                              decoration:
                              BoxDecoration(
                                color:
                                Colors.pink.shade50,

                                borderRadius:
                                BorderRadius.circular(
                                  20,
                                ),
                              ),

                              child: Row(
                                mainAxisSize:
                                MainAxisSize.min,

                                children: [

                                  IconButton(
                                    onPressed: () {
                                      updateQuantity(
                                        flower,
                                        -1,
                                      );
                                    },

                                    icon:
                                    const Icon(
                                      Icons.remove,

                                      size: 18,

                                      color:
                                      Colors.pink,
                                    ),
                                  ),

                                  Text(
                                    "${flower.quantity}",

                                    style:
                                    const TextStyle(
                                      fontWeight:
                                      FontWeight.bold,

                                      fontSize: 16,
                                    ),
                                  ),

                                  IconButton(
                                    onPressed: () {
                                      updateQuantity(
                                        flower,
                                        1,
                                      );
                                    },

                                    icon:
                                    const Icon(
                                      Icons.add,

                                      size: 18,

                                      color:
                                      Colors.pink,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      Column(
                        children: [

                          IconButton(
                            onPressed: () {
                              removeFromCart(
                                flower,
                              );
                            },

                            icon:
                            const Icon(
                              Icons.delete_outline,

                              color: Colors.red,
                            ),
                          ),

                          Text(
                            "₹$itemTotal",

                            style:
                            const TextStyle(
                              color: Colors.pink,

                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          Container(
            width: double.infinity,

            padding:
            const EdgeInsets.fromLTRB(
              20,
              15,
              20,
              20,
            ),

            decoration:
            const BoxDecoration(
              color: Colors.white,
            ),

            child: SafeArea(
              child: Column(
                children: [

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        "Subtotal",

                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      Text(
                        "₹$totalPrice",

                        style:
                        const TextStyle(
                          color: Colors.pink,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 10,
                  ),

                  const Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      Text(
                        "Delivery",

                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),

                      Text(
                        "FREE",

                        style: TextStyle(
                          color: Colors.green,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const Divider(
                    height: 25,
                  ),

                  Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,

                    children: [

                      const Text(
                        "Total",

                        style: TextStyle(
                          fontSize: 20,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        "₹$totalPrice",

                        style:
                        const TextStyle(
                          color: Colors.pink,

                          fontSize: 22,

                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(
                    height: 15,
                  ),

                  SizedBox(
                    width: double.infinity,

                    height: 52,

                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) =>
                            const CheckoutPage(),
                          ),
                        );
                      },

                      style:
                      ElevatedButton.styleFrom(
                        backgroundColor:
                        Colors.pink,

                        foregroundColor:
                        Colors.white,

                        elevation: 3,

                        shape:
                        RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(15),
                        ),
                      ),

                      child: const Text(
                        "CHECKOUT",

                        style: TextStyle(
                          fontSize: 17,

                          fontWeight:
                          FontWeight.bold,

                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}