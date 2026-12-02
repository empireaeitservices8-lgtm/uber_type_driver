import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/dashboard/view/dashboard.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class RateRiderViewModel extends ViewModel {
  static const List<String> feedbackTags = [
    'Polite',
    'On time',
    'Clean',
    'Easy pickup',
    'Good chat',
  ];

  final String riderFirstName = 'Alex';
  final String riderInitial = 'A';
  final TextEditingController commentController = TextEditingController();

  int _rating = 5;
  final Set<String> _selectedTags = {'Polite'};

  int get rating => _rating;
  Set<String> get selectedTags => Set.unmodifiable(_selectedTags);

  void setRating(int value) {
    if (_rating == value) return;
    _rating = value;
    notifyListeners();
  }

  void toggleTag(String tag) {
    if (_selectedTags.contains(tag)) {
      _selectedTags.remove(tag);
    } else {
      _selectedTags.add(tag);
    }
    notifyListeners();
  }

  void onSubmitRating(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Thanks for rating $riderFirstName ($_rating ★)'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.pushNamed(context, DashboardScreen.routeName);
  }

  void onSkip(BuildContext context) {
    Navigator.pushNamed(context, DashboardScreen.routeName);
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }
}
