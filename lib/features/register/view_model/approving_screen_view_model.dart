import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/phone_number/view/phone_number.dart';
import 'package:uber_type_driver/helpers/sp_helper.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/utils/sp_keys.dart' as sp_keys;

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
      title: 'Documents verification',
      subtitle: 'Pending review',
      isCompleted: false,
    ),
    ApprovalStatusItem(
      title: 'Background check',
      subtitle: 'Pending',
      isCompleted: false,
    ),
    ApprovalStatusItem(
      title: 'Vehicle inspection',
      subtitle: 'Pending',
      isCompleted: false,
    ),
  ];

  Future<void> onGoToLogin(BuildContext context) async {
    final sp = await SpHelper.getSP();
    await sp.remove(sp_keys.keyToken);
    await sp.remove(sp_keys.keyIsNewDriver);
    if (!context.mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      PhoneNumberScreen.routeName,
      (route) => false,
    );
  }
}
