/// Recommendation for a specific day
class WashRecommendationEntity {
  final DateTime date;
  final bool isRecommended;
  final int score; // 0-100
  final List<String> reasons;
  final String message;
  final RecommendationLevel level;

  const WashRecommendationEntity({
    required this.date,
    required this.isRecommended,
    required this.score,
    required this.reasons,
    required this.message,
    required this.level,
  });
}

enum RecommendationLevel {
  excellent,  // >= 80
  good,       // 60-79
  acceptable, // 40-59
  poor,       // 20-39
  terrible,   // < 20
}
