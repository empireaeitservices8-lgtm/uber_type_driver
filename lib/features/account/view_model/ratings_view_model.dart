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
  final String overallRating = '4.92';
  final String tripsLabel = '1,240 trips';

  final List<RatingBarBreakdown> breakdown = const [
    RatingBarBreakdown(stars: 5, ratio: 0.90),
    RatingBarBreakdown(stars: 4, ratio: 0.08),
    RatingBarBreakdown(stars: 3, ratio: 0.04),
    RatingBarBreakdown(stars: 2, ratio: 0.03),
    RatingBarBreakdown(stars: 1, ratio: 0.03),
  ];

  final List<String> compliments = const [
    'Great driving · 182',
    'Clean car · 140',
    'Polite · 96',
    'On time · 88',
  ];

  final List<RiderFeedbackItem> recentFeedback = const [
    RiderFeedbackItem(
      initial: 'P',
      riderName: 'Priya',
      comment: 'Smooth ride and very polite!',
      stars: 5,
    ),
    RiderFeedbackItem(
      initial: 'R',
      riderName: 'Rahul',
      comment: 'Reached on time, clean car.',
      stars: 5,
    ),
  ];
}
