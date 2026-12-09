import 'package:flutter/material.dart';

class DemoCardPaymentPage extends StatefulWidget {
final double amount;

const DemoCardPaymentPage({
super.key,
required this.amount,
});

@override
State<DemoCardPaymentPage> createState() =>
_DemoCardPaymentPageState();
}

class _DemoCardPaymentPageState
extends State<DemoCardPaymentPage> {
final _formKey = GlobalKey<FormState>();

final nameController = TextEditingController();
final cardController = TextEditingController();
final expiryController = TextEditingController();
final cvvController = TextEditingController();

bool isProcessing = false;

@override
void dispose() {
nameController.dispose();
cardController.dispose();
expiryController.dispose();
cvvController.dispose();
super.dispose();
}

// Show success dialog, then return true to CheckoutPage.
Future<void> showDemoSuccess() async {
if (!mounted) return;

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

if (!mounted) return;

if (continueToOrder == true) {
Navigator.of(context).pop(true);
}
}

Future<void> completeDemoPayment() async {
if (isProcessing) return;

FocusScope.of(context).unfocus();

final form = _formKey.currentState;

if (form == null || !form.validate()) {
return;
}

setState(() {
isProcessing = true;
});

try {
await showDemoSuccess();
} finally {
if (mounted) {
setState(() {
isProcessing = false;
});
}
}
}

@override
Widget build(BuildContext context) {
const pink = Color(0xFFE88BAA);
const darkPink = Color(0xFF9B4766);

return Scaffold(
backgroundColor: const Color(0xFFFFF7FA),
appBar: AppBar(
title: const Text(
'Demo Card Payment',
style: TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold,
),
),
backgroundColor: pink,
iconTheme: const IconThemeData(
color: Colors.white,
),
),
body: SafeArea(
child: SingleChildScrollView(
padding: const EdgeInsets.all(22),
child: Form(
key: _formKey,
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
const Icon(
Icons.local_florist,
color: pink,
size: 52,
),
const SizedBox(height: 8),
const Text(
'Pétale',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 30,
fontWeight: FontWeight.bold,
color: darkPink,
),
),
const SizedBox(height: 8),
const Text(
'Debit / Credit Card',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 21,
fontWeight: FontWeight.w600,
),
),
const SizedBox(height: 24),

// Demo card preview
Container(
padding: const EdgeInsets.all(22),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [pink, darkPink],
),
borderRadius: BorderRadius.circular(20),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Icon(
Icons.credit_card,
color: Colors.white,
size: 38,
),
const SizedBox(height: 20),
const Text(
'DEMO CARD',
style: TextStyle(
color: Colors.white,
letterSpacing: 2,
),
),
const SizedBox(height: 12),
Text(
'₹${widget.amount.toStringAsFixed(2)}',
style: const TextStyle(
color: Colors.white,
fontSize: 28,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 12),
const Text(
'PROJECT DEMONSTRATION ONLY',
style: TextStyle(
color: Colors.white,
fontSize: 11,
),
),
],
),
),

const SizedBox(height: 24),
const Text(
'Demo Card Details',
style: TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 15),

TextFormField(
controller: nameController,
textCapitalization: TextCapitalization.words,
decoration: const InputDecoration(
labelText: 'Cardholder Name',
prefixIcon: Icon(
Icons.person_outline,
color: pink,
),
border: OutlineInputBorder(),
filled: true,
fillColor: Colors.white,
),
validator: (value) {
if (value == null || value.trim().isEmpty) {
return 'Enter a demo name';
}
return null;
},
),

const SizedBox(height: 14),

TextFormField(
controller: cardController,
keyboardType: TextInputType.number,
maxLength: 16,
decoration: const InputDecoration(
labelText: 'Demo Card Number',
hintText: 'Enter any 16 digits',
prefixIcon: Icon(
Icons.credit_card,
color: pink,
),
border: OutlineInputBorder(),
filled: true,
fillColor: Colors.white,
counterText: '',
),
validator: (value) {
if (value == null ||
!RegExp(r'^\d{16}$')
    .hasMatch(value.trim())) {
return 'Enter 16 digits for the demo';
}
return null;
},
),

const SizedBox(height: 14),

Row(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Expanded(
child: TextFormField(
controller: expiryController,
keyboardType: TextInputType.datetime,
decoration: const InputDecoration(
labelText: 'Expiry (MM/YY)',
hintText: 'MM/YY',
border: OutlineInputBorder(),
filled: true,
fillColor: Colors.white,
),
validator: (value) {
if (value == null ||
!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$')
    .hasMatch(value.trim())) {
return 'Use MM/YY';
}
return null;
},
),
),
const SizedBox(width: 12),
Expanded(
child: TextFormField(
controller: cvvController,
keyboardType: TextInputType.number,
obscureText: true,
maxLength: 3,
decoration: const InputDecoration(
labelText: 'Demo CVV',
counterText: '',
border: OutlineInputBorder(),
filled: true,
fillColor: Colors.white,
),
validator: (value) {
if (value == null ||
!RegExp(r'^\d{3}$')
    .hasMatch(value.trim())) {
return 'Enter 3 digits';
}
return null;
},
),
),
],
),

const SizedBox(height: 16),

Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: Colors.orange.shade50,
borderRadius: BorderRadius.circular(12),
),
child: const Text(
'Demo only: do not enter real card details. '
'This form does not process payments.',
style: TextStyle(
color: Colors.deepOrange,
),
textAlign: TextAlign.center,
),
),

const SizedBox(height: 24),

SizedBox(
height: 52,
child: ElevatedButton(
onPressed: isProcessing
? null
    : completeDemoPayment,
style: ElevatedButton.styleFrom(
backgroundColor: pink,
foregroundColor: Colors.white,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),
child: isProcessing
? const SizedBox(
height: 22,
width: 22,
child: CircularProgressIndicator(
color: Colors.white,
strokeWidth: 2,
),
)
    : const Text(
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
