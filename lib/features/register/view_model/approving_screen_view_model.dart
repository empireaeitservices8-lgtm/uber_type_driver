import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/dashboard/view/dashboard.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class ApprovalStatusItem {
  final String title;
  final String subtitle;
  final bool isCompleted;

  const ApprovalStatusItem({
    required this.title,
    required this.subtitle,
    required this.isCompleted,
  });
}

class ApprovingScreenViewModel extends ViewModel {
  final List<ApprovalStatusItem> statusItems = const [
    ApprovalStatusItem(
      title: 'Documents verified',
      subtitle: 'Licence, RC and insurance',
      isCompleted: true,
    ),
    ApprovalStatusItem(
      title: 'Background check',
      subtitle: 'Completed',
      isCompleted: true,
    ),
    ApprovalStatusItem(
      title: 'Vehicle inspection',
      subtitle: 'Scheduled · 3 Dec, 10 AM',
      isCompleted: false,
    ),
  ];

  void onGoToDashboard(BuildContext context) {
    Navigator.pushNamed(context, DashboardScreen.routeName);
  }
}
