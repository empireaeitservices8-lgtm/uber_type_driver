import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class PayoutRecord {
  final String title;
  final String date;
  final String amount;

  const PayoutRecord({
    required this.title,
    required this.date,
    required this.amount,
  });
}

class WalletPayoutsViewModel extends ViewModel {
  double _availableBalance = 3120.00;
  final String autoPayoutLabel = 'Auto payout Mon, 7 Dec';
  final String bankTitle = 'HDFC Bank •••• 6721';
  final String bankHolder = 'Daniel Kurian';

  final List<PayoutRecord> _payouts = [
    const PayoutRecord(
      title: 'Weekly payout',
      date: 'Mon, 30 Nov',
      amount: '+₹7,980',
    ),
    const PayoutRecord(
      title: 'Weekly payout',
      date: 'Mon, 23 Nov',
      amount: '+₹8,240',
    ),
    const PayoutRecord(
      title: 'Instant cash out',
      date: 'Fri, 20 Nov',
      amount: '+₹1,500',
    ),
  ];

  double get availableBalance => _availableBalance;
  List<PayoutRecord> get payouts => List.unmodifiable(_payouts);

  String get formattedBalance {
    final whole = _availableBalance.floor();
    final decimals =
        ((_availableBalance - whole) * 100).round().toString().padLeft(2, '0');
    final s = whole.toString();
    if (s.length <= 3) return '₹$s.$decimals';
    final lastThree = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    return '₹$rest,$lastThree.$decimals';
  }

  void cashOut(BuildContext context) {
    if (_availableBalance <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No available balance to cash out'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final amountStr = '+₹${_availableBalance.floor()}';
    _payouts.insert(
      0,
      PayoutRecord(
        title: 'Instant cash out',
        date: 'Just now',
        amount: amountStr,
      ),
    );
    _availableBalance = 0;
    notifyListeners();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$amountStr transferred to $bankTitle'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
