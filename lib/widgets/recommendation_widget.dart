import 'package:flutter/material.dart';
import '../models/provider_model.dart';
import '../screens/user/provider_detail_screen.dart';
import 'provider_card.dart';

class RecommendationWidget extends StatelessWidget {
  final List<ProviderModel> providers;
  final String title;

  const RecommendationWidget({
    super.key,
    required this.providers,
    this.title = 'Recommended for You',
  });

  @override
  Widget build(BuildContext context) {
    if (providers.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Row(
          children: [
            Icon(
              Icons.auto_awesome,
              size: 18,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(width: 6),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Horizontal scroll of ProviderCards (fixed width per card)
        SizedBox(
          height: 155,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: providers.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final p = providers[index];
              return SizedBox(
                width: 260,
                child: ProviderCard(
                  provider: p,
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
          ),
        ),
      ],
    );
  }
}
