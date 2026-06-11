import 'package:flutter/material.dart';
import '../../services/provider_service.dart';
import '../../services/recommendation_service.dart';
import '../../models/provider_model.dart';
import '../../widgets/provider_card.dart';
import '../../widgets/recommendation_widget.dart';
import 'provider_detail_screen.dart';

class CategoriesScreen extends StatefulWidget {
  static const routeName = '/categories';

  final String category;

  const CategoriesScreen({super.key, required this.category});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final ProviderService _service = ProviderService();
  final RecommendationService _recService = RecommendationService();

  List<ProviderModel> providers = [];
  List<ProviderModel> recommended = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {
    final List<ProviderModel> data;

    if (widget.category == "All") {
      data = await _service.loadAllProviders();
    } else {
      data = await _service.loadByCategory(widget.category);
    }

    // Only fetch category-specific recommendations for named categories
    final List<ProviderModel> recs = widget.category == "All"
        ? []
        : await _recService.getRecommendations(widget.category, limit: 5);

    if (!mounted) return;

    setState(() {
      providers = data;
      recommended = recs;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF8F5F2),

      appBar: AppBar(title: Text(widget.category), centerTitle: true),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : providers.isEmpty
              ? const Center(
                  child: Text(
                    "No providers found 😔",
                    style: TextStyle(fontSize: 16),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  // +1 for the recommendation header item
                  itemCount: providers.length + 1,
                  itemBuilder: (context, index) {
                    // First item → recommendations section
                    if (index == 0) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 20),
                        child: RecommendationWidget(
                          providers: recommended,
                          title: 'Top Picks in ${widget.category}',
                        ),
                      );
                    }

                    final provider = providers[index - 1];

                    return ProviderCard(
                      provider: provider,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProviderDetailScreen(
                              providerId: provider.id,
                              name: provider.fullName,
                              category: provider.serviceCategory,
                              price: provider.priceRange,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
