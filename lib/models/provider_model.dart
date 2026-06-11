class ProviderModel {
  final String id;
  final String fullName;
  final String gender;
  final String city;
  final String area;
  final String serviceCategory;
  final String subCategory;
  final double ratingAverage;
  final String priceRange;

  const ProviderModel({
    required this.id,
    required this.fullName,
    required this.gender,
    required this.city,
    required this.area,
    required this.serviceCategory,
    required this.subCategory,
    required this.ratingAverage,
    required this.priceRange,
  });

  String get location => area.isNotEmpty ? area : city;

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: json['id']?.toString() ?? '',
      fullName: json['fullName'] ?? '',
      gender: json['gender'] ?? '',
      city: json['city'] ?? '',
      area: json['location'] ?? '',
      serviceCategory: json['serviceCategory'] ?? '',
      subCategory: json['subCategory'] ?? '',
      ratingAverage: (json['ratingAverage'] ?? 0).toDouble(),
      priceRange: json['priceRange'] ?? 'Rs. 0',
    );
  }
}