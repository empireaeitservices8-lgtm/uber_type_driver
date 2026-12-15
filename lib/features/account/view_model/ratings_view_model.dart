import 'package:uber_type_driver/features/account/repo/ratings_repo.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class RatingBarBreakdown {
  final int stars;
  final double ratio;

  const RatingBarBreakdown({required this.stars, required this.ratio});
}

class RiderFeedbackItem {
  final String initial;
  final String riderName;
  final String comment;
  final int stars;

  const RiderFeedbackItem({
    required this.initial,
    required this.riderName,
    required this.comment,
    required this.stars,
  });
}

class RatingsViewModel extends ViewModel {
  final RatingsRepo _repo = RatingsRepo();

  String overallRating = '0.0';
  String tripsLabel = '0 trips';

  final List<RatingBarBreakdown> _breakdown = [
    const RatingBarBreakdown(stars: 5, ratio: 0.0),
    const RatingBarBreakdown(stars: 4, ratio: 0.0),
    const RatingBarBreakdown(stars: 3, ratio: 0.0),
    const RatingBarBreakdown(stars: 2, ratio: 0.0),
    const RatingBarBreakdown(stars: 1, ratio: 0.0),
  ];

  final List<String> _compliments = [];
  final List<RiderFeedbackItem> _recentFeedback = [];

  List<RatingBarBreakdown> get breakdown => List.unmodifiable(_breakdown);
  List<String> get compliments => List.unmodifiable(_compliments);
  List<RiderFeedbackItem> get recentFeedback =>
      List.unmodifiable(_recentFeedback);

  Future<void> loadRatings() async {
    try {
      final data = await _repo.getRatings();
      final ratingVal = data['overall_rating'] ?? data['average_rating'] ?? data['rating'];
      if (ratingVal != null) {
        overallRating = ratingVal.toString();
      }
      final tripsVal = data['total_trips'] ?? data['total_ratings'] ?? data['trips'];
      if (tripsVal != null) {
        tripsLabel = '$tripsVal trips';
      }

      if (data['breakdown'] is Map) {
        final map = Map<String, dynamic>.from(data['breakdown'] as Map);
        for (int i = 0; i < _breakdown.length; i++) {
          final stars = _breakdown[i].stars;
          final rawRatio = map['$stars'] ?? map['star_$stars'];
          if (rawRatio != null) {
            final parsed = double.tryParse(rawRatio.toString()) ?? 0.0;
            _breakdown[i] = RatingBarBreakdown(
              stars: stars,
              ratio: parsed > 1.0 ? (parsed / 100.0).clamp(0.0, 1.0) : parsed.clamp(0.0, 1.0),
            );
          }
        }
      }

      _compliments.clear();
      if (data['compliments'] is List) {
        for (final item in data['compliments'] as List) {
          if (item is Map) {
            final label = (item['label'] ?? item['name'] ?? '').toString();
            final count = item['count'];
            if (label.isNotEmpty) {
              _compliments.add(count != null ? '$label · $count' : label);
            }
          } else if (item != null) {
            _compliments.add(item.toString());
          }
        }
      }

      _recentFeedback.clear();
      final rawFeedback = data['recent_feedback'] ?? data['reviews'] ?? data['feedback'];
      if (rawFeedback is List) {
        for (final item in rawFeedback.whereType<Map>()) {
          final map = Map<String, dynamic>.from(item);
          final name = (map['rider_name'] ?? map['name'] ?? 'Rider').toString();
          final comment = (map['comment'] ?? map['feedback'] ?? '').toString();
          final stars = int.tryParse((map['stars'] ?? map['rating'] ?? 5).toString()) ?? 5;
          _recentFeedback.add(
            RiderFeedbackItem(
              initial: name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : 'R',
              riderName: name,
              comment: comment,
              stars: stars,
            ),
          );
        }
      }
      notifyListeners();
    } catch (_) {}
  }
}
