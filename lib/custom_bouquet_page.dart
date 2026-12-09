import 'package:flutter/material.dart';
import 'flower_data.dart';
import 'cart_page.dart';

class CustomBouquetPage extends StatefulWidget {
  const CustomBouquetPage({super.key});

  @override
  State<CustomBouquetPage> createState() =>
      _CustomBouquetPageState();
}

class _CustomBouquetPageState
    extends State<CustomBouquetPage> {
  bool showBouquet = false;
  String selectedSize = "Medium";
  String selectedWrapping = "Pink";
  bool greetingCard = false;

  final TextEditingController messageController =
  TextEditingController();

  List<Flower> get selectedFlowers =>
      flowers.where((f) => f.isInCart).toList();

  int getPrice(String price) =>
      int.tryParse(price.replaceAll('₹', '').replaceAll(',', '').trim()) ?? 0;

  int get totalFlowers =>
      selectedFlowers.fold(0, (sum, f) => sum + f.quantity);

  int get flowerTotalPrice =>
      selectedFlowers.fold(0, (sum, f) => sum + getPrice(f.price) * f.quantity);

  int get sizePrice =>
      selectedSize == 'Small' ? 0 : selectedSize == 'Medium' ? 100 : 200;

  int get wrappingPrice =>
      selectedWrapping == 'Pink' ? 0 :
      selectedWrapping == 'White' ? 20 :
      selectedWrapping == 'Brown' ? 30 : 80;

  int get cardPrice => greetingCard ? 50 : 0;

  int get totalPrice =>
      flowerTotalPrice + sizePrice + wrappingPrice + cardPrice;

  void addFlower(Flower flower) {
    setState(() {
      if (!flower.isInCart) {
        flower.isInCart = true;
        flower.quantity = 1;
      } else {
        flower.quantity++;
      }
      showBouquet = false;
    });
  }

  void removeFlower(Flower flower) {
    setState(() {
      if (flower.quantity > 1) {
        flower.quantity--;
      } else {
        flower.quantity = 1;
        flower.isInCart = false;
      }
      showBouquet = false;
    });
  }

  void createBouquet() {
    if (selectedFlowers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least one flower 🌸')),
      );
      return;
    }
    setState(() => showBouquet = true);
  }

  void addBouquetToCart() {
    if (selectedFlowers.isEmpty) return;

    customBouquet = CustomBouquet(
      selectedFlowers: List<Flower>.from(selectedFlowers),
      size: selectedSize,
      wrapping: selectedWrapping,
      greetingCard: greetingCard,
      message: messageController.text.trim(),
      totalPrice: totalPrice,
      totalFlowers: totalFlowers,
    );

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }

  List<Color> get wrappingColors {
    switch (selectedWrapping) {
      case 'White':
        return [Colors.white, const Color(0xFFE0E0E0)];
      case 'Brown':
        return [const Color(0xFFD7AD7A), const Color(0xFF9C6238)];
      case 'Luxury':
        return [const Color(0xFFE2C36B), const Color(0xFFA67B22)];
      default:
        return [const Color(0xFFFFD2E0), const Color(0xFFED8EAE)];
    }
  }

  Widget flowerImage(Flower flower, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          flower.image,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: flower.color.withOpacity(0.2),
            child: Icon(Icons.local_florist, color: flower.color),
          ),
        ),
      ),
    );
  }

  Widget buildBouquet() {
    if (selectedFlowers.isEmpty) return const SizedBox();

    final List<Flower> bunch = [];
    for (final flower in selectedFlowers) {
      for (int i = 0; i < flower.quantity; i++) {
        bunch.add(flower);
      }
    }

    final double width = selectedSize == 'Small'
        ? 250
        : selectedSize == 'Large'
        ? 310
        : 280;

    final List<Offset> positions = [
      Offset(width * .34, 8),
      Offset(width * .18, 25),
      Offset(width * .50, 20),
      Offset(width * .04, 55),
      Offset(width * .30, 48),
      Offset(width * .57, 55),
      Offset(width * .73, 62),
      Offset(width * .15, 88),
      Offset(width * .39, 82),
      Offset(width * .62, 92),
    ];

    return SizedBox(
      width: width,
      height: 390,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
// Back wrapping paper
          Positioned(
            left: 10,
            top: 145,
            child: ClipPath(
              clipper: BouquetPaperClipper(),
              child: Container(
                width: width - 20,
                height: 235,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: wrappingColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),

// Stems
          for (int i = 0; i < 5; i++)
            Positioned(
              left: width * (.30 + i * .075),
              top: 110,
              child: Transform.rotate(
                angle: (i - 2) * .08,
                child: Container(
                  width: 4,
                  height: 205,
                  decoration: BoxDecoration(
                    color: const Color(0xFF43864A),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),

// Leaves
          Positioned(
            left: width * .15,
            top: 155,
            child: Transform.rotate(
              angle: -.45,
              child: Container(
                width: 48,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF43864A),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Positioned(
            right: width * .13,
            top: 165,
            child: Transform.rotate(
              angle: .45,
              child: Container(
                width: 48,
                height: 20,
                decoration: BoxDecoration(
                  color: const Color(0xFF43864A),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),

// Flower heads, overlapping like a real bunch
          for (int i = 0; i < bunch.length && i < 10; i++)
            Positioned(
              left: positions[i].dx,
              top: positions[i].dy,
              child: flowerImage(
                bunch[i],
                selectedSize == 'Small' ? 65 : selectedSize == 'Large' ? 82 : 74,
              ),
            ),

// Front wrapping paper
          Positioned(
            left: width * .18,
            top: 205,
            child: ClipPath(
              clipper: FrontPaperClipper(),
              child: Container(
                width: width * .64,
                height: 165,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: wrappingColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color: wrappingColors.last.withOpacity(.5),
                  ),
                ),
              ),
            ),
          ),

// Ribbon
          Positioned(
            left: width * .22,
            top: 285,
            child: Container(
              width: width * .56,
              height: 13,
              decoration: BoxDecoration(
                color: selectedWrapping == 'Luxury'
                    ? const Color(0xFF9D792B)
                    : const Color(0xFFE85D91),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),

// Bow
          Positioned(
            left: width * .27,
            top: 292,
            child: Row(
              children: [
                Transform.rotate(
                  angle: -.35,
                  child: Container(
                    width: 48,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.pink.shade300,
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Colors.pink,
                    shape: BoxShape.circle,
                  ),
                ),
                Transform.rotate(
                  angle: .35,
                  child: Container(
                    width: 48,
                    height: 30,
                    decoration: BoxDecoration(
                      color: Colors.pink.shade300,
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (greetingCard)
            Positioned(
              right: 0,
              top: 190,
              child: Container(
                width: 62,
                height: 72,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.pink.shade200),
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 5),
                  ],
                ),
                child: Center(
                  child: Text(
                    messageController.text.trim().isEmpty
                        ? 'For You 💗'
                        : messageController.text.trim(),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 9),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: const Text(
          'Create Your Bouquet',
          style: TextStyle(color: Colors.pink, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.pink),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Build Your Own Bouquet 💐',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Choose flowers, size, wrapping and your personal message.'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text('Choose Flowers', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: flowers.length,
              itemBuilder: (context, index) {
                final flower = flowers[index];
                final selected = flower.isInCart;

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.asset(
                          flower.image,
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 65,
                            height: 65,
                            color: flower.color.withOpacity(.15),
                            child: Icon(Icons.local_florist, color: flower.color),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(flower.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 5),
                            Text(flower.price, style: const TextStyle(color: Colors.pink)),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: selected ? () => removeFlower(flower) : null,
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.pink),
                      ),
                      Text(selected ? '${flower.quantity}' : '0'),
                      IconButton(
                        onPressed: () => addFlower(flower),
                        icon: const Icon(Icons.add_circle_outline, color: Colors.pink),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 16),
            const Text('Bouquet Size', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Row(
              children: [
                sizeButton('Small', '₹0'),
                const SizedBox(width: 8),
                sizeButton('Medium', '₹100'),
                const SizedBox(width: 8),
                sizeButton('Large', '₹200'),
              ],
            ),

            const SizedBox(height: 20),
            const Text('Choose Wrapping', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                wrappingButton('Pink', '₹0'),
                wrappingButton('White', '₹20'),
                wrappingButton('Brown', '₹30'),
                wrappingButton('Luxury', '₹80'),
              ],
            ),

            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Greeting Card', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                      Switch(
                        value: greetingCard,
                        activeThumbColor: Colors.pink,
                        onChanged: (value) => setState(() => greetingCard = value),
                      ),
                    ],
                  ),
                  if (greetingCard)
                    TextField(
                      controller: messageController,
                      maxLines: 2,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Write your special message...',
                      ),
                    ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
              child: Column(
                children: [
                  priceRow('Flowers', flowerTotalPrice),
                  priceRow('Size', sizePrice),
                  priceRow('Wrapping', wrappingPrice),
                  if (greetingCard) priceRow('Greeting Card', cardPrice),
                  const Divider(height: 25),
                  priceRow('Total', totalPrice, bold: true),
                ],
              ),
            ),

            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: createBouquet,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, foregroundColor: Colors.white),
                child: const Text('CREATE MY BOUQUET'),
              ),
            ),

            if (showBouquet) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: Column(
                  children: [
                    const Text('Your Bouquet 💐', style: TextStyle(fontSize: 24, color: Colors.pink, fontWeight: FontWeight.bold)),
                    Text('$selectedSize • $selectedWrapping Wrapping'),
                    const SizedBox(height: 15),
                    Center(child: buildBouquet()),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: addBouquetToCart,
                        icon: const Icon(Icons.shopping_cart_outlined),
                        label: const Text('ADD BOUQUET TO CART'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.pink, foregroundColor: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget sizeButton(String size, String price) {
    final selected = selectedSize == size;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          selectedSize = size;
          showBouquet = false;
        }),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.pink : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.pink.shade100),
          ),
          child: Column(
            children: [
              Text(size, style: TextStyle(color: selected ? Colors.white : Colors.pink, fontWeight: FontWeight.bold)),
              Text(price, style: TextStyle(color: selected ? Colors.white70 : Colors.grey, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  Widget wrappingButton(String wrapping, String price) {
    final selected = selectedWrapping == wrapping;
    return GestureDetector(
      onTap: () => setState(() {
        selectedWrapping = wrapping;
        showBouquet = false;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? Colors.pink : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.pink.shade100),
        ),
        child: Column(
          children: [
            Text(wrapping, style: TextStyle(color: selected ? Colors.white : Colors.pink, fontWeight: FontWeight.bold)),
            Text(price, style: TextStyle(color: selected ? Colors.white70 : Colors.grey, fontSize: 11)),
          ],
        ),
      ),
    );
  }

  Widget priceRow(String title, int price, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: TextStyle(fontSize: bold ? 19 : 14, fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
          Text('₹$price', style: TextStyle(color: bold ? Colors.pink : Colors.black, fontSize: bold ? 20 : 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class BouquetPaperClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..quadraticBezierTo(size.width * .5, 35, size.width, 0)
      ..lineTo(size.width - 25, size.height)
      ..lineTo(25, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class FrontPaperClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(5, 0)
      ..quadraticBezierTo(size.width * .5, 28, size.width - 5, 0)
      ..lineTo(size.width - 20, size.height)
      ..lineTo(20, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

