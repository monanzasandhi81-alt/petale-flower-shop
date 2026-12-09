import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import 'package:firebase_auth/firebase_auth.dart';

import 'order_data.dart';
import 'order_tracking_page.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  bool isLoading = true;

  List<Order> firebaseOrders = [];

  @override
  void initState() {
    super.initState();
    loadOrdersFromFirebase();
  }

  // =====================================================
  // LOAD ORDERS FROM FIREBASE
  // =====================================================

  Future<void> loadOrdersFromFirebase() async {
    final User? user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      return;
    }

    if (mounted) {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final snapshot = await firestore.FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .get();

      final List<Order> loadedOrders = [];

      for (final doc in snapshot.docs) {
        final data = doc.data();

        // =================================================
        // ITEMS
        // =================================================

        final List<OrderItem> items = [];

        final dynamic rawItems = data['items'];

        if (rawItems is List) {
          for (final item in rawItems) {
            if (item is Map) {
              items.add(
                OrderItem(
                  title: item['title']?.toString() ?? '',
                  price: item['price']?.toString() ?? '0',
                  image: item['image']?.toString() ?? '',
                  quantity:
                  (item['quantity'] as num?)?.toInt() ?? 1,
                ),
              );
            }
          }
        }

        // =================================================
        // ORDER DATE
        // =================================================

        DateTime orderDate = DateTime.now();

        final dynamic createdAt = data['createdAt'];

        if (createdAt is firestore.Timestamp) {
          orderDate = createdAt.toDate();
        }

        // =================================================
        // STATUS
        // =================================================

        String status =
            data['status']?.toString() ?? 'Order Placed';

        // Checkout Firebase me "Placed" save karta hai.
        // Tracking page ke liye ise "Order Placed" kar rahe hain.
        if (status == 'Placed') {
          status = 'Order Placed';
        }

        // =================================================
        // CREATE ORDER OBJECT
        // =================================================

        loadedOrders.add(
          Order(
            orderId:
            data['orderId']?.toString() ?? doc.id,

            customerName:
            data['customerName']?.toString() ?? '',

            mobile:
            data['mobile']?.toString() ?? '',

            address:
            data['address']?.toString() ?? '',

            city:
            data['city']?.toString() ?? '',

            pincode:
            data['pincode']?.toString() ?? '',

            items: items,

            totalPrice:
            (data['totalPrice'] as num?)?.toInt() ?? 0,

            orderDate: orderDate,

            status: status,
          ),
        );
      }

      if (!mounted) return;

      setState(() {
        firebaseOrders = loadedOrders;
        isLoading = false;
      });
    } catch (e) {
      debugPrint(
        "Firebase Orders Error: $e",
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Unable to load orders: $e",
          ),
        ),
      );
    }
  }

  // =====================================================
  // BUILD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,

      // =====================================================
      // APP BAR
      // =====================================================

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
          "My Orders",
          style: TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,

        actions: [
          IconButton(
            onPressed: loadOrdersFromFirebase,
            icon: const Icon(
              Icons.refresh,
              color: Colors.pink,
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
          : firebaseOrders.isEmpty
          ? _emptyOrders()
          : _ordersList(),
    );
  }

  // =====================================================
  // EMPTY ORDERS
  // =====================================================

  Widget _emptyOrders() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 110,
              width: 110,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.10),
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                size: 60,
                color: Colors.pink,
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "No Orders Yet",
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              "Your placed orders will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pink,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text(
                "CONTINUE SHOPPING",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // ORDERS LIST
  // =====================================================

  Widget _ordersList() {
    return ListView.builder(
      padding: const EdgeInsets.all(18),

      itemCount: firebaseOrders.length,

      itemBuilder: (context, index) {
        final Order order = firebaseOrders[index];

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderTrackingPage(
                  order: order,
                ),
              ),
            );
          },

          borderRadius: BorderRadius.circular(20),

          child: Container(
            margin: const EdgeInsets.only(
              bottom: 15,
            ),

            padding: const EdgeInsets.all(16),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),

              boxShadow: [
                BoxShadow(
                  color: Colors.pink.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                // =================================
                // ORDER HEADER
                // =================================

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

                  children: [
                    Expanded(
                      child: Text(
                        "Order #${_shortOrderId(order.orderId)}",
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),

                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius:
                        BorderRadius.circular(20),
                      ),

                      child: Text(
                        order.status,
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                // =================================
                // CUSTOMER
                // =================================

                Text(
                  "Customer: ${order.customerName}",
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 13,
                  ),
                ),

                const Divider(
                  height: 25,
                ),

                // =================================
                // ORDER ITEMS
                // =================================

                ...order.items.map(
                      (item) {
                    final int price =
                        int.tryParse(
                          item.price
                              .replaceAll("₹", "")
                              .replaceAll(",", "")
                              .trim(),
                        ) ??
                            0;

                    // num -> int error fixed
                    final int itemTotal =
                    (price * item.quantity).toInt();

                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: 12,
                      ),

                      child: Row(
                        children: [
                          // IMAGE
                          ClipRRect(
                            borderRadius:
                            BorderRadius.circular(12),

                            child: Image.asset(
                              item.image,
                              height: 65,
                              width: 65,
                              fit: BoxFit.cover,
                            ),
                          ),

                          const SizedBox(width: 12),

                          // DETAILS
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,

                              children: [
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow:
                                  TextOverflow.ellipsis,

                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  "Quantity: ${item.quantity}",
                                  style:
                                  const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          Text(
                            "₹$itemTotal",
                            style: const TextStyle(
                              color: Colors.pink,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const Divider(
                  height: 20,
                ),

                // =================================
                // TOTAL
                // =================================

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      "₹${order.totalPrice}",
                      style: const TextStyle(
                        color: Colors.pink,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // =================================
                // DELIVERY ADDRESS
                // =================================

                Container(
                  width: double.infinity,

                  padding: const EdgeInsets.all(12),

                  decoration: BoxDecoration(
                    color: Colors.pink.shade50,
                    borderRadius:
                    BorderRadius.circular(12),
                  ),

                  child: Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: Colors.pink,
                        size: 20,
                      ),

                      const SizedBox(width: 8),

                      Expanded(
                        child: Text(
                          "${order.address}, "
                              "${order.city} - "
                              "${order.pincode}",

                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // =================================
                // MOBILE
                // =================================

                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      color: Colors.pink,
                      size: 18,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      order.mobile,
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 13,
                      ),
                    ),

                    const Spacer(),

                    const Text(
                      "Track Order →",
                      style: TextStyle(
                        color: Colors.pink,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // =====================================================
  // SHORT ORDER ID
  // =====================================================

  String _shortOrderId(String orderId) {
    if (orderId.length <= 6) {
      return orderId;
    }

    return orderId.substring(
      orderId.length - 6,
    );
  }
}