import 'package:uber_type_driver/providers/view_model.dart';

enum TripHistoryFilter { all, completed, cancelled }

class TripHistoryItem {
  final String route;
  final String meta;
  final String paymentMethod;
  final String amount;
  final bool isCompleted;

  const TripHistoryItem({
    required this.route,
    required this.meta,
    required this.paymentMethod,
    required this.amount,
    required this.isCompleted,
  });
}

class TripHistoryViewModel extends ViewModel {
  static const List<TripHistoryItem> _allTrips = [
    TripHistoryItem(
      route: 'Central Mall → Tech Park',
      meta: '30 Nov · 8:58 AM · 5.8 km',
      paymentMethod: 'Cash',
      amount: '₹204',
      isCompleted: true,
    ),
    TripHistoryItem(
      route: 'City Hospital → Railway Stn',
      meta: '30 Nov · 7:40 AM · 3.1 km',
      paymentMethod: 'UPI',
      amount: '₹96',
      isCompleted: true,
    ),
    TripHistoryItem(
      route: 'Beach Road → Airport',
      meta: '29 Nov · 9:15 PM · 18 km',
      paymentMethod: 'Cash',
      amount: '₹512',
      isCompleted: true,
    ),
    TripHistoryItem(
      route: 'Palm Street → City Mall',
      meta: '29 Nov · 6:02 PM · 4.2 km',
      paymentMethod: 'UPI',
      amount: '₹0',
      isCompleted: false,
    ),
    TripHistoryItem(
      route: 'Lake Road → Tech Park',
      meta: '29 Nov · 5:10 PM · 7.6 km',
      paymentMethod: 'Cash',
      amount: '₹248',
      isCompleted: true,
    ),
  ];

  TripHistoryFilter _filter = TripHistoryFilter.all;

  TripHistoryFilter get filter => _filter;

  List<TripHistoryItem> get filteredTrips {
    switch (_filter) {
      case TripHistoryFilter.all:
        return _allTrips;
      case TripHistoryFilter.completed:
        return _allTrips.where((t) => t.isCompleted).toList();
      case TripHistoryFilter.cancelled:
        return _allTrips.where((t) => !t.isCompleted).toList();
    }
  }

  void setFilter(TripHistoryFilter filter) {
    if (_filter == filter) return;
    _filter = filter;
    notifyListeners();
  }
}
