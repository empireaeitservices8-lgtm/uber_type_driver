import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/register/view/approving_screen.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/register/repo/register_bank_details_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class RegisterBankDetailsViewModel extends ViewModel {
  final RegisterBankDetailsRepo _repo = RegisterBankDetailsRepo();

  final TextEditingController holderNameController = TextEditingController();
  final TextEditingController bankNameController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController ifscController = TextEditingController();
  final TextEditingController upiController = TextEditingController();

  bool _isPrimaryAccount = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get isPrimaryAccount => _isPrimaryAccount;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  void setPrimaryAccount(bool value) {
    if (_isPrimaryAccount == value) return;
    _isPrimaryAccount = value;
    notifyListeners();
  }

  void onFieldChanged(String _) {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  Future<void> onSubmitForReview(BuildContext context) async {
    if (_isSubmitting) return;
    final holderName = holderNameController.text.trim();
    final bankName = bankNameController.text.trim();
    final accountNumber =
        accountNumberController.text.replaceAll(RegExp(r'\s+'), '');
    final ifsc = ifscController.text.trim().toUpperCase();
    final upi = upiController.text.trim();

    if (holderName.isEmpty) {
      _errorMessage = 'Please enter the account holder name';
      notifyListeners();
      return;
    }
    if (bankName.isEmpty) {
      _errorMessage = 'Please enter the bank name';
      notifyListeners();
      return;
    }
    if (accountNumber.length < 6) {
      _errorMessage = 'Please enter a valid bank account number';
      notifyListeners();
      return;
    }
    if (ifsc.length < 6) {
      _errorMessage = 'Please enter a valid IFSC code';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isSubmitting = true;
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

      _isSubmitting = false;
      notifyListeners();

      if (!context.mounted) return;
      Navigator.pushNamed(context, ApprovingScreen.routeName);
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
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
