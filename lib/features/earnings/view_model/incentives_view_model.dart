import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/earnings/repo/incentives_repo.dart';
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
  final IncentivesRepo _repo = IncentivesRepo();

  String questTag = 'WEEKLY QUEST';
  String questTitle = 'No active quest';
  String questSubtitle = 'Check back soon for new bonuses';
  int completedTrips = 0;
  int targetTrips = 0;
  String endsInLabel = '';

  final List<PeakHourBonus> _peakBonuses = [];

  double get questProgress =>
      targetTrips <= 0 ? 0.0 : (completedTrips / targetTrips).clamp(0.0, 1.0);

  List<PeakHourBonus> get peakBonuses => List.unmodifiable(_peakBonuses);

  Future<void> loadIncentives() async {
    try {
      final data = await _repo.getIncentives();
      final quest = data['quest'] is Map
          ? Map<String, dynamic>.from(data['quest'] as Map)
          : data['weekly_quest'] is Map
              ? Map<String, dynamic>.from(data['weekly_quest'] as Map)
              : data;

      if (quest['title'] != null) {
        questTitle = quest['title'].toString();
      }
      if (quest['subtitle'] != null || quest['bonus_amount'] != null) {
        questSubtitle = quest['subtitle']?.toString() ??
            'Earn a ₹${quest['bonus_amount']} bonus';
      }
      completedTrips = int.tryParse(
            (quest['completed_trips'] ?? quest['current_trips'] ?? 0)
                .toString(),
          ) ??
          0;
      targetTrips = int.tryParse(
            (quest['target_trips'] ?? quest['required_trips'] ?? 0).toString(),
          ) ??
          0;
      if (quest['ends_in'] != null) {
        endsInLabel = quest['ends_in'].toString();
      }

      _peakBonuses.clear();
      final rawBonuses =
          data['peak_bonuses'] ?? data['bonuses'] ?? data['incentives'];
      if (rawBonuses is List) {
        for (final item in rawBonuses.whereType<Map>()) {
          final map = Map<String, dynamic>.from(item);
          _peakBonuses.add(
            PeakHourBonus(
              title: (map['title'] ?? 'Bonus').toString(),
              subtitle: (map['subtitle'] ?? map['description'] ?? '').toString(),
              reward: (map['reward'] ?? map['multiplier'] ?? '').toString(),
              icon: Icons.bolt_rounded,
              cardColor: ZipoColors.focusedOtpFill,
              iconBgColor: Colors.white,
              accentColor: ZipoColors.primaryPurple,
            ),
          );
        }
      }
      notifyListeners();
    } catch (_) {}
  }
}
