import 'package:flutter/material.dart';
import 'home_page.dart';

class OrderSuccessPage extends StatelessWidget {
  final String customerName;

  const OrderSuccessPage({
    super.key,
    required this.customerName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,

      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),

          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),

            decoration: BoxDecoration(
              color: Colors.white,

              borderRadius:
              BorderRadius.circular(25),

              boxShadow: [
                BoxShadow(
                  color:
                  Colors.pink.withOpacity(0.12),
                  blurRadius: 15,
                  offset:
                  const Offset(0, 6),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [

                // SUCCESS ICON
                Container(
                  height: 100,
                  width: 100,

                  decoration: BoxDecoration(
                    color:
                    Colors.pink.shade50,
                    shape:
                    BoxShape.circle,
                  ),

                  child: const Icon(
                    Icons.check,
                    color: Colors.pink,
                    size: 60,
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  "Order Placed!",
                  textAlign:
                  TextAlign.center,

                  style: TextStyle(
                    fontSize: 30,
                    fontWeight:
                    FontWeight.bold,
                    color: Colors.pink,
                  ),
                ),

                const SizedBox(height: 12),

                Text(
                  "Thank you, $customerName! 🌸",

                  textAlign:
                  TextAlign.center,

                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight:
                    FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Your beautiful flowers are being "
                      "prepared with love. Your order "
                      "will be delivered soon.",

                  textAlign:
                  TextAlign.center,

                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 15,
                    height: 1.5,
                  ),
                ),

                const SizedBox(height: 30),

                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton(
                    onPressed: () {

                      Navigator.pushAndRemoveUntil(
                        context,

                        MaterialPageRoute(
                          builder: (context) =>
                          const HomePage(),
                        ),

                            (route) => false,
                      );
                    },

                    style:
                    ElevatedButton.styleFrom(
                      backgroundColor:
                      Colors.pink,
                      foregroundColor:
                      Colors.white,

                      shape:
                      RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(
                            15),
                      ),
                    ),

                    child: const Text(
                      "CONTINUE SHOPPING",
                      style: TextStyle(
                        fontSize: 16,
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
      ),
    );
  }
}