import 'package:flutter/material.dart';
import 'order_data.dart';

class OrderTrackingPage extends StatelessWidget {
  final Order order;

  const OrderTrackingPage({
    super.key,
    required this.order,
  });

  int get currentStep {
    switch (order.status) {
      case "Order Placed":
        return 0;
      case "Confirmed":
        return 1;
      case "Preparing":
        return 2;
      case "Out for Delivery":
        return 3;
      case "Delivered":
        return 4;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),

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
          "Track Order",
          style: TextStyle(
            color: Colors.pink,
            fontWeight: FontWeight.bold,
          ),
        ),

        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // =========================================
            // ORDER HEADER
            // =========================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.pink.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    "Order #${order.orderId.substring(order.orderId.length - 6)}",

                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    "Customer: ${order.customerName}",

                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    "Total: ₹${order.totalPrice}",

                    style: const TextStyle(
                      color: Colors.pink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              "Order Status",

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            // =========================================
            // TRACKING
            // =========================================

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Column(
                children: [
                  trackingStep(
                    icon: Icons.shopping_cart_outlined,
                    title: "Order Placed",
                    subtitle: "Your order has been received",
                    step: 0,
                  ),

                  trackingLine(0),

                  trackingStep(
                    icon: Icons.check_circle_outline,
                    title: "Confirmed",
                    subtitle: "Your order has been confirmed",
                    step: 1,
                  ),

                  trackingLine(1),

                  trackingStep(
                    icon: Icons.local_florist_outlined,
                    title: "Preparing",
                    subtitle: "Your flowers are being prepared",
                    step: 2,
                  ),

                  trackingLine(2),

                  trackingStep(
                    icon: Icons.local_shipping_outlined,
                    title: "Out for Delivery",
                    subtitle: "Your order is on the way",
                    step: 3,
                  ),

                  trackingLine(3),

                  trackingStep(
                    icon: Icons.home_outlined,
                    title: "Delivered",
                    subtitle: "Order delivered successfully",
                    step: 4,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // =========================================
            // DELIVERY ADDRESS
            // =========================================

            const Text(
              "Delivery Details",

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),

              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    color: Colors.pink,
                    size: 25,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      "${order.address}, "
                          "${order.city} - "
                          "${order.pincode}",

                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            // =========================================
            // ORDER ITEMS
            // =========================================

            const Text(
              "Order Items",

              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),

              child: Column(
                children: order.items.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(
                      bottom: 12,
                    ),

                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius:
                          BorderRadius.circular(10),

                          child: Image.asset(
                            item.image,
                            height: 55,
                            width: 55,
                            fit: BoxFit.cover,
                          ),
                        ),

                        const SizedBox(width: 12),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,

                            children: [
                              Text(
                                item.title,

                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              const SizedBox(height: 4),

                              Text(
                                "Qty: ${item.quantity}",

                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // TRACKING STEP
  // =====================================================

  Widget trackingStep({
    required IconData icon,
    required String title,
    required String subtitle,
    required int step,
  }) {
    final bool completed =
        step <= currentStep;

    final bool active =
        step == currentStep;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Container(
          height: 48,
          width: 48,

          decoration: BoxDecoration(
            color: completed
                ? Colors.pink
                : Colors.grey.shade200,

            shape: BoxShape.circle,
          ),

          child: Icon(
            icon,

            color: completed
                ? Colors.white
                : Colors.grey,

            size: 23,
          ),
        ),

        const SizedBox(width: 14),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [
              Text(
                title,

                style: TextStyle(
                  fontSize: 16,

                  fontWeight:
                  FontWeight.bold,

                  color: active
                      ? Colors.pink
                      : Colors.black87,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                subtitle,

                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // TRACKING LINE
  // =====================================================

  Widget trackingLine(int step) {
    final bool completed =
        step < currentStep;

    return Container(
      height: 35,
      width: 3,

      margin: const EdgeInsets.only(
        left: 22,
      ),

      color: completed
          ? Colors.pink
          : Colors.grey.shade300,
    );
  }
}