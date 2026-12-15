import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/earnings/repo/wallet_payouts_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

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
  final WalletPayoutsRepo _repo = WalletPayoutsRepo();

  double _availableBalance = 0.0;
  String _autoPayoutLabel = '';
  String _bankTitle = 'No bank account linked';
  String _bankHolder = 'Add a bank account in Account > Bank details';
  bool _isFetching = false;
  String? _errorMessage;

  final List<PayoutRecord> _payouts = [];

  double get availableBalance => _availableBalance;
  String get autoPayoutLabel => _autoPayoutLabel;
  String get bankTitle => _bankTitle;
  String get bankHolder => _bankHolder;
  bool get isFetching => _isFetching;
  String? get errorMessage => _errorMessage;
  List<PayoutRecord> get payouts => List.unmodifiable(_payouts);

  Future<void> loadWallet() async {
    _isFetching = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final wallet = await _repo.getDriverWallet();
      final rawBalance = wallet['balance'] ??
          wallet['available_balance'] ??
          wallet['wallet_balance'] ??
          0;
      _availableBalance = double.tryParse(rawBalance.toString()) ?? 0.0;

      final autoPayout = wallet['auto_payout_label'] ??
          wallet['next_payout_date'] ??
          wallet['auto_payout'];
      if (autoPayout != null && autoPayout.toString().trim().isNotEmpty) {
        _autoPayoutLabel = autoPayout.toString().trim();
      }

      if (wallet['bank_account'] is Map) {
        _applyBankInfo(Map<String, dynamic>.from(wallet['bank_account'] as Map));
      }

      _payouts.clear();
      final rawTransactions = wallet['payouts'] ??
          wallet['transactions'] ??
          wallet['history'];
      if (rawTransactions is List) {
        for (final item in rawTransactions.whereType<Map>()) {
          final map = Map<String, dynamic>.from(item);
          final title = (map['title'] ??
                  map['description'] ??
                  map['transaction_type'] ??
                  'Payout')
              .toString();
          final date =
              (map['date'] ?? map['created_at'] ?? map['timestamp'] ?? '')
                  .toString();
          final amt = map['amount']?.toString() ?? '0';
          _payouts.add(
            PayoutRecord(
              title: title,
              date: date,
              amount: amt.startsWith('₹') || amt.startsWith('+') || amt.startsWith('-')
                  ? amt
                  : '+₹$amt',
            ),
          );
        }
      }
    } catch (e) {
      _errorMessage = WebAPIService.extractErrorMessage(e);
    }

    // Load linked primary bank account if not provided in wallet payload.
    if (_bankTitle == 'No bank account linked') {
      try {
        final accounts = await _repo.getBankAccounts();
        if (accounts.isNotEmpty) {
          final primary = accounts.firstWhere(
            (a) => a['is_primary'] == true,
            orElse: () => accounts.first,
          );
          _applyBankInfo(primary);
        }
      } catch (_) {}
    }

    _isFetching = false;
    notifyListeners();
  }

  void _applyBankInfo(Map<String, dynamic> bank) {
    final bankName = bank['bank_name']?.toString().trim() ?? '';
    final accNum = bank['account_number']?.toString().trim() ?? '';
    final last4 =
        accNum.length >= 4 ? accNum.substring(accNum.length - 4) : accNum;
    if (bankName.isNotEmpty || last4.isNotEmpty) {
      _bankTitle = [
        if (bankName.isNotEmpty) bankName,
        if (last4.isNotEmpty) '•••• $last4',
      ].join(' ');
    }
    final holder = bank['account_holder_name']?.toString().trim() ?? '';
    if (holder.isNotEmpty) {
      _bankHolder = holder;
    }
  }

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

  Future<void> cashOut(BuildContext context) async {
    if (_availableBalance <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No available balance to cash out'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    try {
      final amountStr = _availableBalance.toStringAsFixed(2);
      await _repo.requestCashOut(amount: amountStr);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('₹$amountStr cash out requested to $_bankTitle'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      await loadWallet();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(WebAPIService.extractErrorMessage(e)),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
