import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioScreenState();
}

class _PortfolioScreenState extends State<PortfolioScreen> {
  final picker = ImagePicker();

  bool isUploading = false;

  // 🔥 CLOUDINARY DETAILS
  
  final String cloudName = "dkx9nytka";

  final String uploadPreset = "portfolio_upload";

  // 🔥 PICK & UPLOAD IMAGE
  Future<void> pickAndUpload() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked == null) return;

    if (!mounted) return;

    setState(() {
      isUploading = true;
    });

    try {
      // 🔥 CLOUDINARY API URL
      final uri = Uri.parse(
        "https://api.cloudinary.com/v1_1/$cloudName/image/upload",
      );

      // 🔥 MULTIPART REQUEST
      final request = http.MultipartRequest("POST", uri);

      // 🔥 UPLOAD PRESET
      request.fields['upload_preset'] = uploadPreset;

      // 🔥 IMAGE FILE
      request.files.add(await http.MultipartFile.fromPath('file', picked.path));

      // 🔥 SEND REQUEST
      final response = await request.send();

      // 🔥 SUCCESS
      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();

        final data = jsonDecode(responseData);

        final imageUrl = data['secure_url'];

        // 🔥 SAVE URL IN FIRESTORE
        await FirebaseFirestore.instance
            .collection('providers')
            .doc(user.uid)
            .collection('portfolio')
            .add({
              "imageUrl": imageUrl,

              "createdAt": FieldValue.serverTimestamp(),
            });

        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Image Uploaded")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Upload Failed: ${response.statusCode}")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    if (!mounted) return;

    setState(() {
      isUploading = false;
    });
  }

  // 🔥 DELETE IMAGE
  Future<void> deleteImage(String docId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await FirebaseFirestore.instance
        .collection('providers')
        .doc(user.uid)
        .collection('portfolio')
        .doc(docId)
        .delete();

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Image Deleted")));
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("My Portfolio")),
        body: const Center(child: Text("Please log in")),
      );
    }

    final userId = user.uid;
    final primary = Theme.of(context).colorScheme.primary;

    final gold = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(title: const Text("My Portfolio")),

      floatingActionButton: FloatingActionButton(
        backgroundColor: primary,

        onPressed: isUploading ? null : pickAndUpload,

        child: isUploading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Icon(Icons.add),
      ),

      body: Column(
        children: [
          // 🔥 HEADER
          Container(
            width: double.infinity,

            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [primary, gold]),

              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(25),
              ),
            ),

            child: const Text(
              "Show your best work to attract more clients",

              style: TextStyle(color: Colors.white),

              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 10),

          // 🔥 PORTFOLIO GRID
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('providers')
                  .doc(userId)
                  .collection('portfolio')
                  .orderBy('createdAt', descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text("Error loading portfolio"));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No Portfolio Yet"));
                }

                final items = snapshot.data!.docs;

                return GridView.builder(
                  padding: const EdgeInsets.all(12),

                  itemCount: items.length,

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,

                    crossAxisSpacing: 10,

                    mainAxisSpacing: 10,
                  ),

                  itemBuilder: (context, index) {
                    final doc = items[index];

                    final imageUrl = doc['imageUrl'];

                    return Stack(
                      children: [
                        // 🖼️ IMAGE
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),

                          child: Image.network(
                            imageUrl,

                            fit: BoxFit.cover,

                            width: double.infinity,

                            height: double.infinity,

                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) {
                                return child;
                              }

                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            },

                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade300,

                                child: const Center(
                                  child: Icon(Icons.broken_image, size: 40),
                                ),
                              );
                            },
                          ),
                        ),

                        // ❌ DELETE BUTTON
                        Positioned(
                          top: 5,
                          right: 5,

                          child: GestureDetector(
                            onTap: () => deleteImage(doc.id),

                            child: Container(
                              padding: const EdgeInsets.all(6),

                              decoration: BoxDecoration(
                                color: Colors.black54,

                                borderRadius: BorderRadius.circular(10),
                              ),

                              child: const Icon(
                                Icons.delete,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
