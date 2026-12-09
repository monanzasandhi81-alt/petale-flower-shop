import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'flower_data.dart';
import 'demo_qr_payment_page.dart';
import 'demo_card_payment_page.dart';
import 'order_success_page.dart';

class CheckoutPage extends StatefulWidget {
const CheckoutPage({super.key});

@override
State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

final TextEditingController nameController = TextEditingController();
final TextEditingController mobileController = TextEditingController();
final TextEditingController addressController = TextEditingController();
final TextEditingController cityController = TextEditingController();
final TextEditingController pincodeController = TextEditingController();

String selectedPaymentMethod = 'Cash on Delivery';
bool isPlacingOrder = false;

int getPrice(String price) {
return int.tryParse(
price.replaceAll('₹', '').replaceAll(',', '').trim(),
) ??
0;
}

List<Flower> get cartItems =>
flowers.where((flower) => flower.isInCart).toList();

int get subtotal {
int total = 0;
for (final flower in cartItems) {
total += getPrice(flower.price) * flower.quantity;
}
return total;
}

// Clear both Firebase cart and local cart.
Future<void> clearCartFromFirebase(String uid) async {
final firestore = FirebaseFirestore.instance;

final cartRef =
firestore.collection('users').doc(uid).collection('cart');

// Delete all cart documents in batches of up to 500.
while (true) {
final snapshot = await cartRef.limit(450).get();

if (snapshot.docs.isEmpty) break;

final batch = firestore.batch();

for (final doc in snapshot.docs) {
batch.delete(doc.reference);
}

await batch.commit();
}

// Clear local cart only after Firebase deletion succeeds.
for (final flower in flowers) {
flower.isInCart = false;
flower.quantity = 1;
}
}

Future<void> placeOrder() async {
if (isPlacingOrder) return;
if (!_formKey.currentState!.validate()) return;

if (cartItems.isEmpty) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Your cart is empty.')),
);
return;
}

final User? user = FirebaseAuth.instance.currentUser;

if (user == null) {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(content: Text('Please login first.')),
);
return;
}

// Demo UPI payment
if (selectedPaymentMethod == 'UPI') {
final bool? demoCompleted = await Navigator.push<bool>(
context,
MaterialPageRoute(
builder: (context) => DemoQrPaymentPage(
amount: subtotal.toDouble(),
),
),
);

if (!mounted || demoCompleted != true) return;
}

// Demo card payment
if (selectedPaymentMethod == 'Debit / Credit Card') {
final bool? demoCompleted = await Navigator.push<bool>(
context,
MaterialPageRoute(
builder: (context) => DemoCardPaymentPage(
amount: subtotal.toDouble(),
),
),
);

if (!mounted || demoCompleted != true) return;
}

setState(() {
isPlacingOrder = true;
});

try {
final firestore = FirebaseFirestore.instance;
final customerName = nameController.text.trim();
final orderTotal = subtotal;

// Save the exact items ordered before clearing the cart.
final firebaseItems = cartItems.map((flower) {
final price = getPrice(flower.price);

return <String, dynamic>{
'title': flower.title,
'price': flower.price,
'image': flower.image,
'quantity': flower.quantity,
'itemTotal': price * flower.quantity,
};
}).toList();

final orderId = 'PET${DateTime.now().millisecondsSinceEpoch}';

final orderRef = firestore
    .collection('users')
    .doc(user.uid)
    .collection('orders')
    .doc(orderId);

await orderRef.set({
'orderId': orderId,
'customerName': customerName,
'mobile': mobileController.text.trim(),
'address': addressController.text.trim(),
'city': cityController.text.trim(),
'pincode': pincodeController.text.trim(),
'paymentMethod': selectedPaymentMethod,
'items': firebaseItems,
'subtotal': orderTotal,
'deliveryFee': 0,
'totalPrice': orderTotal,
'paymentStatus': selectedPaymentMethod == 'Cash on Delivery'
? 'Pending - Cash on Delivery'
    : 'Demo Only - Not Paid',
'status': 'Placed',
'createdAt': FieldValue.serverTimestamp(),
});

// Delete Firebase cart and reset local cart.
await clearCartFromFirebase(user.uid);

if (!mounted) return;

setState(() {
isPlacingOrder = false;
});

ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
backgroundColor: Colors.green,
content: Text('Order saved and cart cleared successfully!'),
),
);

await Future.delayed(const Duration(milliseconds: 500));

if (!mounted) return;

Navigator.pushReplacement(
context,
MaterialPageRoute(
builder: (context) => OrderSuccessPage(
customerName: customerName,
),
),
);
} on FirebaseException catch (e) {
if (!mounted) return;

setState(() {
isPlacingOrder = false;
});

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text('Firebase Error: ${e.code}'),
),
);
} catch (e) {
if (!mounted) return;

setState(() {
isPlacingOrder = false;
});

ScaffoldMessenger.of(context).showSnackBar(
SnackBar(content: Text('Order Error: $e')),
);
}
}

@override
void dispose() {
nameController.dispose();
mobileController.dispose();
addressController.dispose();
cityController.dispose();
pincodeController.dispose();
super.dispose();
}

// Reusable text field
Widget buildTextField({
required TextEditingController controller,
required String label,
required IconData icon,
TextInputType keyboardType = TextInputType.text,
int maxLines = 1,
String? Function(String?)? validator,
}) {
return Padding(
padding: const EdgeInsets.only(bottom: 14),
child: TextFormField(
controller: controller,
keyboardType: keyboardType,
maxLines: maxLines,
validator: validator,
decoration: InputDecoration(
labelText: label,
alignLabelWithHint: maxLines > 1,
prefixIcon: Icon(icon, color: Colors.pink),
filled: true,
fillColor: Colors.pink.shade50,
border: OutlineInputBorder(
borderRadius: BorderRadius.circular(15),
borderSide: BorderSide.none,
),
),
),
);
}

// Payment option
Widget paymentOption({
required String title,
required String subtitle,
required IconData icon,
}) {
final selected = selectedPaymentMethod == title;

return GestureDetector(
behavior: HitTestBehavior.opaque,
onTap: () {
setState(() {
selectedPaymentMethod = title;
});
},
child: Container(
margin: const EdgeInsets.only(bottom: 8),
padding: const EdgeInsets.symmetric(
horizontal: 10,
vertical: 12,
),
decoration: BoxDecoration(
color: selected ? Colors.pink.shade50 : Colors.white,
borderRadius: BorderRadius.circular(15),
border: Border.all(
color: selected ? Colors.pink : Colors.grey.shade200,
width: selected ? 1.5 : 1,
),
),
child: Row(
children: [
Container(
height: 45,
width: 45,
decoration: BoxDecoration(
color: Colors.pink.shade50,
borderRadius: BorderRadius.circular(12),
),
child: Icon(icon, color: Colors.pink),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
title,
style: const TextStyle(
fontSize: 16,
fontWeight: FontWeight.w600,
),
),
const SizedBox(height: 3),
Text(
subtitle,
style: const TextStyle(
color: Colors.grey,
fontSize: 12,
),
),
],
),
),
Radio<String>(
value: title,
groupValue: selectedPaymentMethod,
activeColor: Colors.pink,
onChanged: (value) {
if (value == null) return;
setState(() {
selectedPaymentMethod = value;
});
},
),
],
),
),
);
}

Widget summaryRow(
String title,
String value, {
double titleSize = 14,
double valueSize = 14,
Color valueColor = Colors.black87,
}) {
return Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(
title,
style: TextStyle(
fontSize: titleSize,
fontWeight:
title == 'Total' ? FontWeight.bold : FontWeight.normal,
color: title == 'Total' ? Colors.black : Colors.grey,
),
),
Text(
value,
style: TextStyle(
fontSize: valueSize,
fontWeight: FontWeight.bold,
color: valueColor,
),
),
],
);
}

@override
Widget build(BuildContext context) {
final items = cartItems;

return Scaffold(
backgroundColor: Colors.pink.shade50,
appBar: AppBar(
backgroundColor: Colors.white,
elevation: 0,
leading: IconButton(
onPressed: () => Navigator.pop(context),
icon: const Icon(Icons.arrow_back, color: Colors.pink),
),
title: const Text(
'Checkout',
style: TextStyle(
color: Colors.pink,
fontWeight: FontWeight.bold,
fontSize: 22,
),
),
centerTitle: true,
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(18),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Text(
'Delivery Details',
style: TextStyle(
fontSize: 23,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 15),
Container(
width: double.infinity,
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(20),
),
child: Column(
children: [
buildTextField(
controller: nameController,
label: 'Full Name',
icon: Icons.person_outline,
validator: (value) =>
value == null || value.trim().isEmpty
? 'Please enter your name'
    : null,
),
buildTextField(
controller: mobileController,
label: 'Mobile Number',
icon: Icons.phone_outlined,
keyboardType: TextInputType.phone,
validator: (value) {
if (value == null ||
!RegExp(r'^\d{10}$').hasMatch(value.trim())) {
return 'Enter a valid 10-digit number';
}
return null;
},
),
buildTextField(
controller: addressController,
label: 'Delivery Address',
icon: Icons.location_on_outlined,
maxLines: 3,
validator: (value) =>
value == null || value.trim().isEmpty
? 'Please enter address'
    : null,
),
buildTextField(
controller: cityController,
label: 'City',
icon: Icons.location_city_outlined,
validator: (value) =>
value == null || value.trim().isEmpty
? 'Please enter city'
    : null,
),
buildTextField(
controller: pincodeController,
label: 'Pincode',
icon: Icons.pin_drop_outlined,
keyboardType: TextInputType.number,
validator: (value) {
if (value == null ||
!RegExp(r'^\d{6}$').hasMatch(value.trim())) {
return 'Enter a valid 6-digit pincode';
}
return null;
},
),
],
),
),
const SizedBox(height: 25),
const Text(
'Order Summary',
style: TextStyle(
fontSize: 23,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 15),
Container(
width: double.infinity,
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(20),
),
child: Column(
children: [
if (items.isEmpty)
const Padding(
padding: EdgeInsets.all(12),
child: Text('Your cart is empty.'),
),
...items.map((flower) {
final itemTotal =
getPrice(flower.price) * flower.quantity;

return Padding(
padding: const EdgeInsets.only(bottom: 12),
child: Row(
children: [
ClipRRect(
borderRadius: BorderRadius.circular(10),
child: Image.asset(
flower.image,
height: 55,
width: 55,
fit: BoxFit.cover,
errorBuilder: (_, __, ___) =>
const Icon(
Icons.local_florist,
color: Colors.pink,
size: 40,
),
),
),
const SizedBox(width: 12),
Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
flower.title,
style: const TextStyle(
fontWeight: FontWeight.bold,
),
),
Text('Qty: ${flower.quantity}'),
],
),
),
Text(
'₹$itemTotal',
style: const TextStyle(
color: Colors.pink,
fontWeight: FontWeight.bold,
),
),
],
),
);
}),
const Divider(height: 25),
summaryRow('Subtotal', '₹$subtotal'),
const SizedBox(height: 10),
summaryRow(
'Delivery',
'FREE',
valueColor: Colors.green,
),
const Divider(height: 25),
summaryRow(
'Total',
'₹$subtotal',
titleSize: 20,
valueSize: 23,
valueColor: Colors.pink,
),
],
),
),
const SizedBox(height: 25),
const Text(
'Payment Method',
style: TextStyle(
fontSize: 23,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 15),
Container(
width: double.infinity,
padding: const EdgeInsets.all(10),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(20),
),
child: Column(
children: [
paymentOption(
title: 'Cash on Delivery',
subtitle: 'Pay when your flowers arrive',
icon: Icons.payments_outlined,
),
paymentOption(
title: 'UPI',
subtitle: 'Demo QR - no real payment',
icon: Icons.account_balance_wallet_outlined,
),
paymentOption(
title: 'Debit / Credit Card',
subtitle: 'Demo only - no card payment',
icon: Icons.credit_card_outlined,
),
],
),
),
const SizedBox(height: 15),
Container(
width: double.infinity,
padding: const EdgeInsets.all(14),
decoration: BoxDecoration(
color: Colors.pink.shade50,
borderRadius: BorderRadius.circular(15),
),
child: Row(
children: [
const Icon(Icons.check_circle, color: Colors.pink),
const SizedBox(width: 8),
Expanded(
child: Text(
'Selected: $selectedPaymentMethod',
style: const TextStyle(
color: Colors.pink,
fontWeight: FontWeight.w600,
),
),
),
],
),
),
const SizedBox(height: 25),
SizedBox(
width: double.infinity,
height: 55,
child: ElevatedButton.icon(
onPressed: isPlacingOrder || items.isEmpty
? null
    : placeOrder,
icon: isPlacingOrder
? const SizedBox(
height: 20,
width: 20,
child: CircularProgressIndicator(
color: Colors.white,
strokeWidth: 2,
),
)
    : const Icon(Icons.check_circle_outline),
label: Text(
isPlacingOrder ? 'PLEASE WAIT...' : 'PLACE ORDER',
style: const TextStyle(
fontSize: 17,
fontWeight: FontWeight.bold,
letterSpacing: 1,
),
),
style: ElevatedButton.styleFrom(
backgroundColor: Colors.pink,
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(15),
),
),
),
),
const SizedBox(height: 30),
],
),
),
),
);
}
}