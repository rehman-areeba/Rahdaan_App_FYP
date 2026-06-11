import '../models/provider_model.dart';
import 'provider_service.dart';

class RecommendationService {
  final ProviderService _providerService = ProviderService();

  // GNN-inspired scoring:
  // Node similarity  → same category = high weight (0.6)
  // Node feature     → ratingAverage normalised (0.3)
  // Edge weight      → price tier affinity (0.1)
  static const double _categoryWeight = 0.6;
  static const double _ratingWeight = 0.3;
  static const double _priceWeight = 0.1;

  // Category similarity graph (hand-crafted edges, GNN neighbourhood)
  static const Map<String, List<String>> _categoryGraph = {
    'Balochi Embroidery': ['Hand Embroidery', 'Mirror Work'],
    'Hand Embroidery':    ['Balochi Embroidery', 'Mirror Work', 'Party Wear'],
    'Mirror Work':        ['Balochi Embroidery', 'Hand Embroidery', 'Wedding Wear'],
    'Shalwar Kameez':     ['Party Wear', 'Wedding Wear'],
    'Party Wear':         ['Wedding Wear', 'Shalwar Kameez', 'Hand Embroidery'],
    'Wedding Wear':       ['Party Wear', 'Mirror Work', 'Balochi Embroidery'],
    'Crochet':            ['Hand Embroidery', 'Shalwar Kameez'],
  };

  // Price tier: extract lower bound from "Rs. X - Y" strings
  int _parseLowerPrice(String priceRange) {
    final match = RegExp(r'[\d,]+').firstMatch(priceRange);
    if (match == null) return 0;
    return int.tryParse(match.group(0)!.replaceAll(',', '')) ?? 0;
  }

  // Normalise a value into [0, 1] given min/max bounds
  double _normalise(double value, double min, double max) {
    if (max == min) return 1.0;
    return (value - min) / (max - min);
  }

  double _score(
    ProviderModel p,
    String targetCategory,
    double maxRating,
    double minRating,
    double maxPrice,
    double minPrice,
  ) {
    // Category node similarity score
    double categoryScore = 0.0;
    if (p.serviceCategory == targetCategory) {
      categoryScore = 1.0;
    } else {
      final neighbours = _categoryGraph[targetCategory] ?? [];
      if (neighbours.contains(p.serviceCategory)) categoryScore = 0.5;
    }

    // Rating feature score (normalised)
    final ratingScore = _normalise(p.ratingAverage, minRating, maxRating);

    // Price affinity score — prefer mid-range providers
    final lowerPrice = _parseLowerPrice(p.priceRange).toDouble();
    final priceScore = 1.0 - _normalise(lowerPrice, minPrice, maxPrice);

    return (_categoryWeight * categoryScore) +
        (_ratingWeight * ratingScore) +
        (_priceWeight * priceScore);
  }

  Future<List<ProviderModel>> getRecommendations(
    String category, {
    int limit = 10,
  }) async {
    final all = await _providerService.loadAllProviders();
    if (all.isEmpty) return [];

    // Pre-compute bounds for normalisation (single pass)
    final ratings = all.map((p) => p.ratingAverage).toList();
    final prices  = all.map((p) => _parseLowerPrice(p.priceRange).toDouble()).toList();

    final maxRating = ratings.reduce((a, b) => a > b ? a : b);
    final minRating = ratings.reduce((a, b) => a < b ? a : b);
    final maxPrice  = prices.reduce((a, b) => a > b ? a : b);
    final minPrice  = prices.reduce((a, b) => a < b ? a : b);

    // Score every provider
    final scored = all.map((p) {
      return _ScoredProvider(
        provider: p,
        score: _score(p, category, maxRating, minRating, maxPrice, minPrice),
      );
    }).toList();

    // Sort descending by score
    scored.sort((a, b) => b.score.compareTo(a.score));

    return scored.take(limit).map((s) => s.provider).toList();
  }
}

class _ScoredProvider {
  final ProviderModel provider;
  final double score;
  const _ScoredProvider({required this.provider, required this.score});
}
