import '../models/provider_model.dart';
import 'provider_service.dart';

/// GNN-Inspired Graph-Based Recommendation System
/// Implements single-layer neighborhood aggregation with weighted similarity graph
class RecommendationService {
  final ProviderService _providerService = ProviderService();

  // Cache parsed prices to avoid repeated regex operations
  final Map<String, int> _priceCache = {};

  // Aggregation formula: h_i = α·f(x_i) + (1-α)·Σ(w_ij·f(x_j)) / Σ(w_ij)
  // where α controls self vs neighbor contribution
  static const double _alpha = 0.6; // Self-feature weight
  static const double _oneMinusAlpha = 0.4; // Precomputed (1 - α)

  // Feature extraction weights for node representation
  static const double _wCategory = 0.4;
  static const double _wRating = 0.4;
  static const double _wPrice = 0.2;

  // Graph structure: hand-crafted adjacency based on domain knowledge
  static const Map<String, List<String>> _categoryGraph = {
    'Balochi Embroidery': ['Hand Embroidery', 'Mirror Work'],
    'Hand Embroidery': ['Balochi Embroidery', 'Mirror Work', 'Party Wear'],
    'Mirror Work': ['Balochi Embroidery', 'Hand Embroidery', 'Wedding Wear'],
    'Shalwar Kameez': ['Party Wear', 'Wedding Wear'],
    'Party Wear': ['Wedding Wear', 'Shalwar Kameez', 'Hand Embroidery'],
    'Wedding Wear': ['Party Wear', 'Mirror Work', 'Balochi Embroidery'],
    'Crochet': ['Hand Embroidery', 'Shalwar Kameez'],
  };

  // Precompiled regex for price parsing
  static final _priceRegex = RegExp(r'[\d,]+');

  int _parseLowerPrice(String priceRange) {
    return _priceCache.putIfAbsent(priceRange, () {
      final match = _priceRegex.firstMatch(priceRange);
      if (match == null) return 0;
      return int.tryParse(match.group(0)!.replaceAll(',', '')) ?? 0;
    });
  }

  /// Get top-rated providers across all categories
  Future<List<ProviderModel>> getTopRated({int limit = 10}) async {
    final providers = await _providerService.loadAllProviders();
    if (providers.isEmpty) return [];

    // Sort by rating descending, then by name for consistency
    providers.sort((a, b) {
      final ratingCompare = b.ratingAverage.compareTo(a.ratingAverage);
      if (ratingCompare != 0) return ratingCompare;
      return a.fullName.compareTo(b.fullName);
    });

    return providers.take(limit).toList();
  }

  double _extractNodeFeatures(
    ProviderModel node,
    String queryCategory,
    double ratingRange,
    double minRating,
    double priceRange,
    double minPrice,
  ) {
    // Category relevance score
    double catScore = 0.0;
    if (node.serviceCategory == queryCategory) {
      catScore = 1.0;
    } else if (_categoryGraph[queryCategory]?.contains(node.serviceCategory) ?? false) {
      catScore = 0.6;
    }

    // Normalized rating feature
    final ratingScore = (node.ratingAverage - minRating) / ratingRange;

    // Normalized price feature
    final nodePrice = _parseLowerPrice(node.priceRange).toDouble();
    final priceScore = (nodePrice - minPrice) / priceRange;

    return (_wCategory * catScore) + (_wRating * ratingScore) + (_wPrice * priceScore);
  }

  double _computeEdgeWeight(
    ProviderModel nodeI,
    ProviderModel nodeJ,
    int priceI,
    int priceJ,
  ) {
    // Category similarity component
    double catSim = 0.0;
    if (nodeI.serviceCategory == nodeJ.serviceCategory) {
      catSim = 1.0;
    } else if (_categoryGraph[nodeI.serviceCategory]?.contains(nodeJ.serviceCategory) ?? false) {
      catSim = 0.6;
    }

    // Rating similarity component
    final ratingDiff = (nodeI.ratingAverage - nodeJ.ratingAverage).abs();
    final ratingSim = 1.0 - (ratingDiff * 0.2).clamp(0.0, 1.0);

    // Price similarity component
    final avgPrice = (priceI + priceJ) * 0.5;
    final priceSim = avgPrice > 0 ? 
                     1.0 - ((priceI - priceJ).abs() / avgPrice).clamp(0.0, 1.0) : 1.0;

    return (0.5 * catSim) + (0.3 * ratingSim) + (0.2 * priceSim);
  }

  Map<String, double> _aggregateNeighborhood(
    List<ProviderModel> nodes,
    Map<String, double> nodeFeatures,
    List<int> parsedPrices,
  ) {
    final aggregatedRepresentations = <String, double>{};
    const edgeThreshold = 0.4;
    final n = nodes.length;

    for (var i = 0; i < n; i++) {
      final nodeI = nodes[i];
      double neighborhoodSum = 0.0;
      double normalizationSum = 0.0;

      for (var j = 0; j < n; j++) {
        if (i == j) continue;

        final edgeWeight = _computeEdgeWeight(
          nodeI, nodes[j], parsedPrices[i], parsedPrices[j],
        );
        
        if (edgeWeight > edgeThreshold) {
          final neighborFeature = nodeFeatures[nodes[j].id]!;
          neighborhoodSum += edgeWeight * neighborFeature;
          normalizationSum += edgeWeight;
        }
      }

      final selfFeature = nodeFeatures[nodeI.id]!;
      final neighborhoodFeature = normalizationSum > 0 
          ? neighborhoodSum / normalizationSum
          : selfFeature;

      aggregatedRepresentations[nodeI.id] = 
          _alpha * selfFeature + _oneMinusAlpha * neighborhoodFeature;
    }

    return aggregatedRepresentations;
  }

  Future<List<ProviderModel>> getRecommendations(
    String category, {
    int limit = 10,
  }) async {
    final providerNodes = await _providerService.loadAllProviders();
    if (providerNodes.isEmpty) return [];

    // Parse prices once and cache
    final parsedPrices = List<int>.generate(
      providerNodes.length,
      (i) => _parseLowerPrice(providerNodes[i].priceRange),
      growable: false,
    );

    // Compute normalization parameters in single pass
    double maxRating = providerNodes[0].ratingAverage;
    double minRating = maxRating;
    int maxPrice = parsedPrices[0];
    int minPrice = maxPrice;

    for (var i = 1; i < providerNodes.length; i++) {
      final rating = providerNodes[i].ratingAverage;
      if (rating > maxRating) maxRating = rating;
      if (rating < minRating) minRating = rating;
      
      final price = parsedPrices[i];
      if (price > maxPrice) maxPrice = price;
      if (price < minPrice) minPrice = price;
    }

    const epsilon = 0.01;
    final ratingRange = (maxRating - minRating) + epsilon;
    final priceRange = (maxPrice - minPrice) + epsilon;

    // Extract node features
    final nodeFeatures = <String, double>{};
    for (final node in providerNodes) {
      nodeFeatures[node.id] = _extractNodeFeatures(
        node, category, ratingRange, minRating, priceRange, minPrice.toDouble(),
      );
    }

    // Neighborhood aggregation
    final aggregatedScores = _aggregateNeighborhood(
      providerNodes, nodeFeatures, parsedPrices,
    );

    // Rank and return top-k
    final rankedProviders = List<_ScoredProvider>.generate(
      providerNodes.length,
      (i) => _ScoredProvider(
        provider: providerNodes[i],
        score: aggregatedScores[providerNodes[i].id]!,
      ),
      growable: false,
    );

    rankedProviders.sort((a, b) => b.score.compareTo(a.score));

    return rankedProviders.take(limit).map((s) => s.provider).toList();
  }
}

class _ScoredProvider {
  final ProviderModel provider;
  final double score;
  const _ScoredProvider({required this.provider, required this.score});
}
