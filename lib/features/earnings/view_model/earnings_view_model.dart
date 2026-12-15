import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/earnings/repo/earnings_repo.dart';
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
  final EarningsRepo _repo = EarningsRepo();

  final Map<EarningsPeriod, EarningsPeriodSummary> _periodData = {
    EarningsPeriod.day: const EarningsPeriodSummary(
      heading: 'Today',
      totalFormatted: '₹0',
      trendBadge: '0%',
      trips: 0,
      onlineHours: '0h',
      tips: '₹0',
      cashVsOnline: '₹0 cash · ₹0 online',
      tripsSubtitle: '0 trips today',
      defaultSelectedIndex: 0,
      bars: [
        EarningsBarData(label: '8a', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: '10a', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: '12p', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: '2p', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: '4p', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: '6p', amount: 0, normalizedHeight: 0.06),
      ],
    ),
    EarningsPeriod.week: const EarningsPeriodSummary(
      heading: 'This week',
      totalFormatted: '₹0',
      trendBadge: '0%',
      trips: 0,
      onlineHours: '0h',
      tips: '₹0',
      cashVsOnline: '₹0 cash · ₹0 online',
      tripsSubtitle: '0 trips this week',
      defaultSelectedIndex: 0,
      bars: [
        EarningsBarData(label: 'Mon', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'Tue', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'Wed', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'Thu', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'Fri', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'Sat', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'Sun', amount: 0, normalizedHeight: 0.06),
      ],
    ),
    EarningsPeriod.month: const EarningsPeriodSummary(
      heading: 'This month',
      totalFormatted: '₹0',
      trendBadge: '0%',
      trips: 0,
      onlineHours: '0h',
      tips: '₹0',
      cashVsOnline: '₹0 cash · ₹0 online',
      tripsSubtitle: '0 trips this month',
      defaultSelectedIndex: 0,
      bars: [
        EarningsBarData(label: 'W1', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'W2', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'W3', amount: 0, normalizedHeight: 0.06),
        EarningsBarData(label: 'W4', amount: 0, normalizedHeight: 0.06),
      ],
    ),
  };

  EarningsPeriod _selectedPeriod = EarningsPeriod.week;
  int _selectedBarIndex = 0;

  EarningsPeriod get selectedPeriod => _selectedPeriod;
  EarningsPeriodSummary get summary => _periodData[_selectedPeriod]!;
  int get selectedBarIndex => _selectedBarIndex;

  Future<void> loadEarnings({EarningsPeriod? period}) async {
    final target = period ?? _selectedPeriod;
    try {
      final data = await _repo.getEarnings(period: target.name);
      final current = _periodData[target]!;
      final totalVal = double.tryParse(
            (data['total_earnings'] ?? data['total'] ?? 0).toString(),
          )?.round() ??
          0;
      final trips = int.tryParse(
            (data['trips'] ?? data['total_trips'] ?? 0).toString(),
          ) ??
          0;
      final rawHours = (data['online_hours'] ?? '0').toString();
      final onlineHours = rawHours.endsWith('h') ? rawHours : '${rawHours}h';
      final tipsVal = double.tryParse((data['tips'] ?? 0).toString())?.round() ?? 0;
      final cashVal =
          double.tryParse((data['cash_earnings'] ?? data['cash'] ?? 0).toString())
                  ?.round() ??
              0;
      final onlineVal = double.tryParse(
            (data['online_earnings'] ?? data['online'] ?? 0).toString(),
          )?.round() ??
          0;
      final trend = (data['trend'] ?? data['trend_badge'] ?? '0%').toString();

      List<EarningsBarData> bars = current.bars;
      final rawBars = data['bars'] ?? data['daily_breakdown'] ?? data['chart'];
      if (rawBars is List && rawBars.isNotEmpty) {
        final parsed = rawBars.whereType<Map>().map((m) {
          final amt =
              double.tryParse((m['amount'] ?? m['earnings'] ?? 0).toString())
                      ?.round() ??
                  0;
          final lbl = (m['label'] ?? m['day'] ?? '').toString();
          return (lbl, amt);
        }).toList();
        if (parsed.isNotEmpty) {
          final maxAmt = parsed.fold<int>(
            1,
            (prev, el) => el.$2 > prev ? el.$2 : prev,
          );
          bars = parsed
              .map(
                (el) => EarningsBarData(
                  label: el.$1,
                  amount: el.$2,
                  normalizedHeight:
                      el.$2 <= 0 ? 0.06 : (el.$2 / maxAmt).clamp(0.12, 1.0),
                ),
              )
              .toList();
        }
      }

      _periodData[target] = EarningsPeriodSummary(
        heading: current.heading,
        totalFormatted: formatAmount(totalVal),
        trendBadge: trend,
        trips: trips,
        onlineHours: onlineHours,
        tips: formatAmount(tipsVal),
        cashVsOnline:
            '${formatAmount(cashVal)} cash · ${formatAmount(onlineVal)} online',
        tripsSubtitle: '$trips trips ${current.heading.toLowerCase()}',
        bars: bars,
        defaultSelectedIndex: 0,
      );
      if (_selectedBarIndex >= bars.length) {
        _selectedBarIndex = 0;
      }
      notifyListeners();
    } catch (_) {}
  }

  void selectPeriod(EarningsPeriod period) {
    if (_selectedPeriod == period) return;
    _selectedPeriod = period;
    _selectedBarIndex = _periodData[period]!.defaultSelectedIndex;
    notifyListeners();
    loadEarnings(period: period);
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
