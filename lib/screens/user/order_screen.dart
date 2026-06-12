import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderScreen extends StatefulWidget {
  final String providerName;
  final String providerId;
  final String category;
  final String? price;

  const OrderScreen({
    super.key,
     required this.providerId, 
    required this.providerName,
    required this.category,
    this.price,
  });

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final detailsController = TextEditingController();

  String paymentMethod = "Cash";
  bool isLoading = false;

  // 🔥 FIREBASE FUNCTION (UPDATED)
  Future<void> placeOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (!_formKey.currentState!.validate()) return;

    if (!mounted) return;

    setState(() => isLoading = true);

    try {
      final clean = widget.price?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
      final parsedPrice = clean.isNotEmpty ? int.parse(clean) : 0;

      await FirebaseFirestore.instance.collection("orders").add({
        "userId": user.uid,
        "userEmail": user.email,
        "providerId": widget.providerId,
        "providerName": widget.providerName,
        "category": widget.category,
        "price": parsedPrice,

        "name": nameController.text.trim(),
        "phone": phoneController.text.trim(),
        "address": addressController.text.trim(),
        "details": detailsController.text.trim(),

        // 🔥 NEW SYSTEM
        "paymentMethod": paymentMethod,
        "paymentStatus": "pending",
        "orderStatus": "pending",

        "createdAt": FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order Placed Successfully")),
      );

      Navigator.pop(context); 

    } 
    catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    if (!mounted) return;

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary; // maroon
    final gold = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Place Order"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔥 HEADER CARD (PREMIUM LOOK)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [primary, gold],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Ordering From",
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.providerName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      widget.category,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 👤 NAME
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Your Name",
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter your name" : null,
              ),

              const SizedBox(height: 15),

              // 📞 PHONE
              TextFormField(
                controller: phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Phone Number",
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter phone number" : null,
              ),

              const SizedBox(height: 15),

              // 📍 ADDRESS
              TextFormField(
                controller: addressController,
                decoration: const InputDecoration(
                  labelText: "Address",
                ),
                validator: (value) =>
                    value!.isEmpty ? "Enter address" : null,
              ),

              const SizedBox(height: 15),

              // 📝 DETAILS
              TextFormField(
                controller: detailsController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: "Order Details",
                ),
              ),

              const SizedBox(height: 20),

              // 💳 PAYMENT SECTION
              const Text(
                "Payment Method",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                ),
                child: Column(
                  children: [
                    RadioListTile(
                      title: const Text("Cash on Delivery"),
                      value: "Cash",
                      groupValue: paymentMethod,
                      onChanged: (value) {
                        setState(() => paymentMethod = value!);
                      },
                    ),
                    RadioListTile(
                      title: const Text("Easypaisa (Coming Soon)"),
                      value: "Easypaisa",
                      groupValue: paymentMethod,
                      onChanged: (value) {
                        setState(() => paymentMethod = value!);
                      },
                    ),
                    RadioListTile(
                      title: const Text("JazzCash (Coming Soon)"),
                      value: "JazzCash",
                      groupValue: paymentMethod,
                      onChanged: (value) {
                        setState(() => paymentMethod = value!);
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              // 🟢 BUTTON
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : placeOrder,
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Confirm Order"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}