import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class DemoQrPaymentPage extends StatelessWidget {
final double amount;

const DemoQrPaymentPage({
super.key,
required this.amount,
});

Future<void> showDemoSuccess(BuildContext context) async {
final bool? continueToOrder = await showDialog<bool>(
context: context,
barrierDismissible: false,
builder: (dialogContext) {
return AlertDialog(
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(20),
),
icon: const Icon(
Icons.check_circle,
color: Colors.green,
size: 60,
),
title: const Text(
'Demo Payment Successful!',
textAlign: TextAlign.center,
),
content: const Text(
'Your demo payment is complete. '
'No real money was transferred.',
textAlign: TextAlign.center,
),
actions: [
TextButton(
onPressed: () {
Navigator.of(dialogContext).pop(true);
},
child: const Text(
'Continue',
style: TextStyle(
color: Color(0xFF9B4766),
fontWeight: FontWeight.bold,
),
),
),
],
);
},
);

if (continueToOrder == true && context.mounted) {
Navigator.of(context).pop(true);
}
}

@override
Widget build(BuildContext context) {
const Color petalPink = Color(0xFFE88BAA);
const Color petalDark = Color(0xFF9B4766);

return Scaffold(
backgroundColor: const Color(0xFFFFF7FA),
appBar: AppBar(
title: const Text(
'Demo QR Payment',
style: TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
),
),
backgroundColor: petalPink,
iconTheme: const IconThemeData(color: Colors.white),
),
body: SafeArea(
child: Center(
child: SingleChildScrollView(
padding: const EdgeInsets.all(24),
child: Column(
children: [
const Icon(
Icons.local_florist,
color: petalPink,
size: 55,
),
const SizedBox(height: 12),
const Text(
'Pétale',
style: TextStyle(
fontSize: 30,
fontWeight: FontWeight.bold,
color: petalDark,
),
),
const SizedBox(height: 8),
const Text(
'Scan QR to Pay',
style: TextStyle(
fontSize: 21,
fontWeight: FontWeight.w600,
),
),
const SizedBox(height: 8),
const Text(
'Demo QR code for college project',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.grey),
),
const SizedBox(height: 24),

// Demo QR: real payment nahi hogi.
Container(
padding: const EdgeInsets.all(18),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(20),
border: Border.all(
color: petalPink,
width: 2,
),
),
child: QrImageView(
data: 'PETALE-DEMO-PAYMENT-NOT-REAL',
version: QrVersions.auto,
size: 220,
backgroundColor: Colors.white,
),
),

const SizedBox(height: 24),
const Text(
'Order Amount',
style: TextStyle(
fontSize: 16,
color: Colors.black54,
),
),
const SizedBox(height: 6),
Text(
'₹${amount.toStringAsFixed(2)}',
style: const TextStyle(
fontSize: 30,
fontWeight: FontWeight.bold,
color: petalDark,
),
),
const SizedBox(height: 12),

Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: Colors.orange.shade50,
borderRadius: BorderRadius.circular(12),
),
child: const Text(
'This is a demo QR. It cannot receive money.',
textAlign: TextAlign.center,
style: TextStyle(color: Colors.deepOrange),
),
),

const SizedBox(height: 24),
SizedBox(
width: double.infinity,
height: 52,
child: ElevatedButton(
style: ElevatedButton.styleFrom(
backgroundColor: petalPink,
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),
onPressed: () => showDemoSuccess(context),
child: const Text(
'Demo Payment Successful',
style: TextStyle(
fontSize: 16,
fontWeight: FontWeight.bold,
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
