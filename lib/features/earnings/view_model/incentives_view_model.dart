import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/widgets/zipo_brand_widgets.dart';

class PeakHourBonus {
  final String title;
  final String subtitle;
  final String reward;
  final IconData icon;
  final Color cardColor;
  final Color iconBgColor;
  final Color accentColor;

  const PeakHourBonus({
    required this.title,
    required this.subtitle,
    required this.reward,
    required this.icon,
    required this.cardColor,
    required this.iconBgColor,
    required this.accentColor,
  });
}

class IncentivesViewModel extends ViewModel {
  final String questTag = 'WEEKLY QUEST';
  final String questTitle = 'Complete 20 trips';
  final String questSubtitle = 'Earn a ₹1,500 bonus';
  final int completedTrips = 14;
  final int targetTrips = 20;
  final String endsInLabel = 'Ends in 2 days';

  double get questProgress => (completedTrips / targetTrips).clamp(0.0, 1.0);

  final List<PeakHourBonus> peakBonuses = const [
    PeakHourBonus(
      title: 'Morning rush',
      subtitle: '7:00 AM – 10:00 AM',
      reward: '1.3x',
      icon: Icons.access_time_rounded,
      cardColor: ZipoColors.focusedOtpFill,
      iconBgColor: Colors.white,
      accentColor: ZipoColors.primaryPurple,
    ),
    PeakHourBonus(
      title: 'Evening rush',
      subtitle: '5:00 PM – 9:00 PM',
      reward: '1.5x',
      icon: Icons.access_time_rounded,
      cardColor: Color(0xFFFFF2D6),
      iconBgColor: Colors.white,
      accentColor: Color(0xFFD98A00),
    ),
    PeakHourBonus(
      title: '3-trip streak',
      subtitle: 'Do 3 trips in a row, get ₹100 extra',
      reward: '₹100',
      icon: Icons.bolt_rounded,
      cardColor: ZipoColors.surfaceCard,
      iconBgColor: ZipoColors.emeraldSoft,
      accentColor: ZipoColors.emerald,
    ),
  ];
}
