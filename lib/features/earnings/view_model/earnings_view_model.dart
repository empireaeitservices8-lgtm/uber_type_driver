import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/earnings/view/incentives.dart';
import 'package:uber_type_driver/features/earnings/view/trip_history.dart';
import 'package:uber_type_driver/features/earnings/view/wallet_payouts.dart';
import 'package:uber_type_driver/providers/view_model.dart';

enum EarningsPeriod { day, week, month }

class EarningsBarData {
  final String label;
  final int amount;
  final double normalizedHeight;

  const EarningsBarData({
    required this.label,
    required this.amount,
    required this.normalizedHeight,
  });
}

class EarningsPeriodSummary {
  final String heading;
  final String totalFormatted;
  final String trendBadge;
  final int trips;
  final String onlineHours;
  final String tips;
  final String cashVsOnline;
  final String tripsSubtitle;
  final List<EarningsBarData> bars;
  final int defaultSelectedIndex;

  const EarningsPeriodSummary({
    required this.heading,
    required this.totalFormatted,
    required this.trendBadge,
    required this.trips,
    required this.onlineHours,
    required this.tips,
    required this.cashVsOnline,
    required this.tripsSubtitle,
    required this.bars,
    required this.defaultSelectedIndex,
  });
}

class EarningsViewModel extends ViewModel {
  static const Map<EarningsPeriod, EarningsPeriodSummary> _periodData = {
    EarningsPeriod.day: EarningsPeriodSummary(
      heading: 'Today',
      totalFormatted: '₹1,240',
      trendBadge: '+8.2%',
      trips: 6,
      onlineHours: '4.5h',
      tips: '₹60',
      cashVsOnline: '₹480 cash · ₹760 online',
      tripsSubtitle: '6 trips today',
      defaultSelectedIndex: 3,
      bars: [
        EarningsBarData(label: '8a', amount: 180, normalizedHeight: 0.42),
        EarningsBarData(label: '10a', amount: 240, normalizedHeight: 0.60),
        EarningsBarData(label: '12p', amount: 140, normalizedHeight: 0.34),
        EarningsBarData(label: '2p', amount: 310, normalizedHeight: 0.92),
        EarningsBarData(label: '4p', amount: 190, normalizedHeight: 0.50),
        EarningsBarData(label: '6p', amount: 180, normalizedHeight: 0.46),
      ],
    ),
    EarningsPeriod.week: EarningsPeriodSummary(
      heading: 'This week',
      totalFormatted: '₹8,420',
      trendBadge: '+12.4%',
      trips: 42,
      onlineHours: '31h',
      tips: '₹320',
      cashVsOnline: '₹3,200 cash · ₹5,220 online',
      tripsSubtitle: '42 trips this week',
      defaultSelectedIndex: 3,
      bars: [
        EarningsBarData(label: 'Mon', amount: 890, normalizedHeight: 0.46),
        EarningsBarData(label: 'Tue', amount: 1210, normalizedHeight: 0.68),
        EarningsBarData(label: 'Wed', amount: 740, normalizedHeight: 0.38),
        EarningsBarData(label: 'Thu', amount: 1540, normalizedHeight: 0.96),
        EarningsBarData(label: 'Fri', amount: 1120, normalizedHeight: 0.60),
        EarningsBarData(label: 'Sat', amount: 1420, normalizedHeight: 0.86),
        EarningsBarData(label: 'Sun', amount: 640, normalizedHeight: 0.32),
      ],
    ),
    EarningsPeriod.month: EarningsPeriodSummary(
      heading: 'This month',
      totalFormatted: '₹32,680',
      trendBadge: '+16.8%',
      trips: 168,
      onlineHours: '124h',
      tips: '₹1,240',
      cashVsOnline: '₹12,400 cash · ₹20,280 online',
      tripsSubtitle: '168 trips this month',
      defaultSelectedIndex: 2,
      bars: [
        EarningsBarData(label: 'W1', amount: 7420, normalizedHeight: 0.72),
        EarningsBarData(label: 'W2', amount: 8140, normalizedHeight: 0.82),
        EarningsBarData(label: 'W3', amount: 9180, normalizedHeight: 0.96),
        EarningsBarData(label: 'W4', amount: 7940, normalizedHeight: 0.78),
      ],
    ),
  };

  EarningsPeriod _selectedPeriod = EarningsPeriod.week;
  int _selectedBarIndex = 3;

  EarningsPeriod get selectedPeriod => _selectedPeriod;
  EarningsPeriodSummary get summary => _periodData[_selectedPeriod]!;
  int get selectedBarIndex => _selectedBarIndex;

  void selectPeriod(EarningsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    _selectedBarIndex = _periodData[period]!.defaultSelectedIndex;
    notifyListeners();
  }

  void selectBar(int index) {
    if (_selectedBarIndex == index) return;
    _selectedBarIndex = index;
    notifyListeners();
  }

  String formatAmount(int amount) {
    final s = amount.toString();
    if (s.length <= 3) return '₹$s';
    final lastThree = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    return '₹$rest,$lastThree';
  }

  void openTripHistory(BuildContext context) {
    Navigator.pushNamed(context, TripHistoryScreen.routeName);
  }

  void openWalletPayouts(BuildContext context) {
    Navigator.pushNamed(context, WalletPayoutsScreen.routeName);
  }

  void openIncentives(BuildContext context) {
    Navigator.pushNamed(context, IncentivesScreen.routeName);
  }
}
