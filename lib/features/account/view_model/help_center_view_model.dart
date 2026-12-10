import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/account/view/safety_toolkit.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class HelpTopicItem {
  final String title;
  final IconData icon;
  final bool opensSafetyToolkit;

  const HelpTopicItem({
    required this.title,
    required this.icon,
    this.opensSafetyToolkit = false,
  });
}

class HelpCenterViewModel extends ViewModel {
  static const List<HelpTopicItem> _allTopics = [
    HelpTopicItem(
      title: 'Earnings & payouts',
      icon: Icons.account_balance_wallet_outlined,
    ),
    HelpTopicItem(
      title: 'Trips & ratings',
      icon: Icons.directions_car_outlined,
    ),
    HelpTopicItem(
      title: 'Documents & vehicle',
      icon: Icons.description_outlined,
    ),
    HelpTopicItem(
      title: 'Safety & incidents',
      icon: Icons.verified_user_outlined,
      opensSafetyToolkit: true,
    ),
    HelpTopicItem(
      title: 'Account & profile',
      icon: Icons.person_outline_rounded,
    ),
  ];

  final TextEditingController searchController = TextEditingController();
  String _query = '';

  List<HelpTopicItem> get filteredTopics {
    if (_query.trim().isEmpty) return _allTopics;
    final lower = _query.trim().toLowerCase();
    return _allTopics
        .where((t) => t.title.toLowerCase().contains(lower))
        .toList();
  }

  void onSearchChanged(String value) {
    _query = value;
    notifyListeners();
  }

  void onTopicTap(BuildContext context, HelpTopicItem topic) {
    if (topic.opensSafetyToolkit) {
      Navigator.pushNamed(context, SafetyToolkitScreen.routeName);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening help articles for ${topic.title}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void onContactSupport(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Starting live chat with XLIV GO Support...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
