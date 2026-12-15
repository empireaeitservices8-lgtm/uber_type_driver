import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/account/repo/bank_details_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class BankDetailsViewModel extends ViewModel {
  final BankDetailsRepo _repo = BankDetailsRepo();

  final TextEditingController holderNameController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController upiController = TextEditingController();

  bool _isPrimaryAccount = true;
  bool _isSaving = false;
  String? _errorMessage;

  bool get isPrimaryAccount => _isPrimaryAccount;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> loadBankDetails() async {
    try {
      final accounts = await _repo.getBankAccounts();
      if (accounts.isEmpty) return;
      final primary = accounts.firstWhere(
        (a) => a['is_primary'] == true,
        orElse: () => accounts.first,
      );
      if (primary['account_holder_name'] != null) {
        holderNameController.text = primary['account_holder_name'].toString();
      }
      if (primary['bank_name'] != null) {
        bankNameController.text = primary['bank_name'].toString();
      }
      if (primary['account_number'] != null) {
        accountNumberController.text = primary['account_number'].toString();
      }
      if (primary['ifsc_code'] != null) {
        ifscController.text = primary['ifsc_code'].toString();
      }
      if (primary['upi_id'] != null) {
        upiController.text = primary['upi_id'].toString();
      }
      if (primary['is_primary'] is bool) {
        _isPrimaryAccount = primary['is_primary'] as bool;
      }
      notifyListeners();
    } catch (_) {
      // Leave fields blank if no bank account exists yet.
    }
  }

  void setPrimaryAccount(bool value) {
    if (_isPrimaryAccount == value) return;
    _isPrimaryAccount = value;
    notifyListeners();
  }

  Future<void> saveBankDetails(BuildContext context) async {
    if (_isSaving) return;
    final holderName = holderNameController.text.trim();
    final bankName = bankNameController.text.trim();
    final accountNumber =
        accountNumberController.text.replaceAll(RegExp(r'\s+'), '');
    final ifsc = ifscController.text.trim().toUpperCase();
    final upi = upiController.text.trim();

    if (holderName.isEmpty ||
        bankName.isEmpty ||
        accountNumber.length < 6 ||
        ifsc.length < 6) {
      _errorMessage = 'Please fill in all required bank details';
      notifyListeners();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage!),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    _errorMessage = null;
    _isSaving = true;
    notifyListeners();

    try {
      await _repo.saveBankAccount(
        accountHolderName: holderName,
        bankName: bankName,
        accountNumber: accountNumber,
        ifscCode: ifsc,
        upiId: upi,
        isPrimary: _isPrimaryAccount,
      );

      _isSaving = false;
      notifyListeners();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bank details saved securely'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      _isSaving = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_errorMessage!),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  void dispose() {
    holderNameController.dispose();
    bankNameController.dispose();
    accountNumberController.dispose();
    ifscController.dispose();
    upiController.dispose();
    super.dispose();
  }
}
