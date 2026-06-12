import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/provider_service.dart';
import '../../services/recommendation_service.dart';
import '../../models/provider_model.dart';
import '../../widgets/search_bar.dart';
import '../../widgets/recommendation_widget.dart';

import 'categories_screen.dart';
import 'inbox_screen.dart';
import 'profile_screen.dart';
import 'provider_detail_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});
  static const routeName = '/user-home';

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ProviderService _service = ProviderService();
  final RecommendationService _recService = RecommendationService();

  List<ProviderModel> providers = [];
  List<ProviderModel> recommended = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    loadAll();
    loadRecommendations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void loadAll() async {
    final data = await _service.loadAllProviders();
    if (!mounted) return;
    setState(() => providers = data);
  }

  void loadRecommendations() async {
    // Get top-rated providers across all categories
    final data = await _recService.getTopRated(limit: 10);
    if (!mounted) return;
    setState(() => recommended = data);
  }

  void onSearch(String query) async {
    if (query.trim().isEmpty) {
      loadAll();
      return;
    }

    if (!mounted) return;

    setState(() => isLoading = true);

    final data = await _service.search(query);

    if (!mounted) return;

    setState(() {
      providers = data;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Scaffold(
        body: const Center(child: Text("Please log in")),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
            BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: "Categories"),
            BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Inbox"),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
          ],
        ),
      );
    }

    final isSearching = _searchController.text.isNotEmpty;

    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.secondary;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [

            // 🔥 HEADER
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, gold],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius:
                    const BorderRadius.vertical(bottom: Radius.circular(30)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 🔝 TOP ROW
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [

                      // ✅ LOGO
                      Image.asset(
                        "assets/images/logo.png",
                        height: 40,
                      ),

                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ProfileScreen()),
                          );
                        },
                        child: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Icon(Icons.person, color: primary),
                        ),
                      )
                    ],
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "Hi ${user?.displayName ?? "User"} 👋",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                    ),
                  ),

                  const SizedBox(height: 5),

                  const Text(
                    "Find skilled artisans near you",
                    style: TextStyle(color: Colors.white70),
                  ),

                  const SizedBox(height: 20),

                  // 🔍 SEARCH
                  RaahdanSearchBar(
                    controller: _searchController,
                    onChanged: onSearch,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 15),

            Expanded(
              child: isSearching
                  ? buildSearchResults()
                  : buildHomeContent(),
            ),
          ],
        ),
      ),

      // 🔻 NAVBAR
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CategoriesScreen(category: "All"),
              ),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InboxScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            );
          }
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.grid_view), label: "Categories"),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: "Inbox"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],
      ),
    );
  }

  // 🔍 SEARCH RESULTS
  Widget buildSearchResults() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (providers.isEmpty) {
      return const Center(child: Text("No results found"));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: providers.length,
      itemBuilder: (context, index) {
        final p = providers[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .primary
                  .withOpacity(0.1),
              child: Icon(Icons.person,
                  color: Theme.of(context).colorScheme.primary),
            ),
            title: Text(p.fullName),
            subtitle: Text(p.serviceCategory),

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProviderDetailScreen(
                    providerId: p.id,
                    name: p.fullName,
                    category: p.serviceCategory,
                    price: p.priceRange,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  // 🏠 HOME CONTENT
  Widget buildHomeContent() {
    final primary = Theme.of(context).colorScheme.primary;
    final gold = Theme.of(context).colorScheme.secondary;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [

        // 🔥 FEATURE CARD
        Container(
          height: 140,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(colors: [primary, gold]),
          ),
          child: const Center(
            child: Text(
              "🔥 Discover Top Artisans",
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),

        const SizedBox(height: 20),

        // ⭐ RECOMMENDATIONS
        RecommendationWidget(providers: recommended),

        const SizedBox(height: 20),

        const Text(
          "Categories",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),

        const SizedBox(height: 15),

        buildCategories(),
      ],
    );
  }

  // 📦 CATEGORY GRID
  Widget buildCategories() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      children: [
        category("Balochi Embroidery", "assets/images/balochi embroidery.jpeg"),
        category("Shalwar Kameez", "assets/images/shalwar kameez.jpeg"),
        category("Mirror Work", "assets/images/mirror work.jpeg"),
        category("Hand Embroidery", "assets/images/hand embroidery.png"),
        category("Party Wear", "assets/images/party wear.png"),
        category("Wedding Wear", "assets/images/wedding wear.jpeg"),
        category("Crochet", "assets/images/crocket.png"),
      ],
    );
  }

  // ✅ CATEGORY CARD
  Widget category(String title, String imgPath) {
    final primary = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          CategoriesScreen.routeName,
          arguments: title,
        );
      },
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Image.asset(imgPath, height: 40),
            ),

            const SizedBox(height: 10),

            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
