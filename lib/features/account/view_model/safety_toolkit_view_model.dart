import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class SafetyToolItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBgColor;
  final Color iconColor;

  const SafetyToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBgColor,
    required this.iconColor,
  });
}

class SafetyToolkitViewModel extends ViewModel {
  final List<SafetyToolItem> tools = const [
    SafetyToolItem(
      title: 'Share trip status',
      subtitle: 'Let family follow your trip live',
      icon: Icons.ios_share_rounded,
      iconBgColor: ZipoColors.focusedOtpFill,
      iconColor: ZipoColors.primaryPurple,
    ),
    SafetyToolItem(
      title: 'Verify rider PIN',
      subtitle: 'Start only with the correct PIN',
      icon: Icons.verified_user_outlined,
      iconBgColor: ZipoColors.emeraldSoft,
      iconColor: ZipoColors.emerald,
    ),
    SafetyToolItem(
      title: 'Trusted contacts',
      subtitle: 'Auto-share trips with 2 people',
      icon: Icons.people_outline_rounded,
      iconBgColor: ZipoColors.focusedOtpFill,
      iconColor: ZipoColors.primaryPurple,
    ),
    SafetyToolItem(
      title: 'Report an incident',
      subtitle: 'Tell us what happened',
      icon: Icons.flag_outlined,
      iconBgColor: ZipoColors.focusedOtpFill,
      iconColor: ZipoColors.primaryPurple,
    ),
  ];

  void triggerEmergencySos(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Emergency 112 & XLIV GO Safety Team alerted with live location'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void onToolTap(BuildContext context, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title selected'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
