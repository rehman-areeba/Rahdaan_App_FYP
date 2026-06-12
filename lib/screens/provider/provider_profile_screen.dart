import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'edit_profile_screen.dart';
import 'portfolio_screen.dart';

class ProviderProfileScreen extends StatelessWidget { 
  static const routeName = '/profile';
  const ProviderProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Profile")),
        body: const Center(child: Text("Please log in to view profile")),
      );
    }

    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Profile"),
      ),

      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('providers')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          
          // 🔥 LOADING
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // ❌ NO DATA
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(
              child: Text("Profile not found"),
            );
          }

          // ✅ SAFE DATA EXTRACTION
          final data = snapshot.data!.data() as Map<String, dynamic>;

          final name = data['name'] ?? user.displayName ?? "Provider";
          final phone = data['phone'] ?? "No phone";
          final category = data['category'] ?? "Not set";
          final isOnline = data['isOnline'] ?? false;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [

              // 🔥 HEADER CARD
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primary, gold],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [

                    // 👤 AVATAR (NEUTRAL)
                    const CircleAvatar(
                      radius: 45,
                      backgroundColor: Colors.white,
                      child: Icon(Icons.person, size: 50, color: Colors.black54),
                    ),

                    const SizedBox(height: 12),

                    // 👤 NAME
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // 📧 EMAIL
                    Text(
                      user.email ?? "",
                      style: const TextStyle(color: Colors.white70),
                    ),

                    const SizedBox(height: 10),

                    // 🟢 ONLINE STATUS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.circle,
                          size: 10,
                          color: isOnline ? Colors.green : Colors.grey,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          isOnline ? "Online" : "Offline",
                          style: const TextStyle(color: Colors.white),
                        )
                      ],
                    )
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔥 DETAILS CARD
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: Column(
                  children: [

                    profileRow(Icons.phone, "Phone", phone),
                    const Divider(),

                    profileRow(Icons.category, "Category", category),
                    const Divider(),

                    profileRow(Icons.location_on, "Location", "Karachi"),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // 🔥 ACTION BUTTONS
              Row(
                children: [

                  // ✏️ EDIT PROFILE
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const EditProfileScreen(),
                          ),
                        );
                      },
                      child: const Text("Edit Profile"),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // 🖼️ PORTFOLIO
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PortfolioScreen(),
                          ),
                        );
                      },
                      child: const Text("Portfolio"),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🔥 PREMIUM INFO CARD
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.workspace_premium, color: Color(0xFFC5A059)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Complete your profile to get more orders & visibility",
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    )
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // 🔥 REUSABLE ROW
  Widget profileRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 10),
        Expanded(child: Text(title)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}