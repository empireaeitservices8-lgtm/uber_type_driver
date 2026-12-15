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
  final List<TripHistoryItem> _allTrips = [];

  TripHistoryFilter _filter = TripHistoryFilter.all;

  TripHistoryFilter get filter => _filter;

  List<TripHistoryItem> get filteredTrips {
    switch (_filter) {
      case TripHistoryFilter.all:
        return List.unmodifiable(_allTrips);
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
