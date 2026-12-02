import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/register/view/approving_screen.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class RegisterBankDetailsViewModel extends ViewModel {
  final TextEditingController holderNameController = TextEditingController();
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
    if (holderNameController.text.trim().isEmpty) {
      _errorMessage = 'Please enter the account holder name';
      notifyListeners();
      return;
    }
    if (accountNumberController.text.trim().length < 6) {
      _errorMessage = 'Please enter a valid bank account number';
      notifyListeners();
      return;
    }
    if (ifscController.text.trim().length < 6) {
      _errorMessage = 'Please enter a valid IFSC code';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 500));

    _isSubmitting = false;
    notifyListeners();

    if (!context.mounted) return;
    Navigator.pushNamed(context, ApprovingScreen.routeName);
  }

  @override
  void dispose() {
    holderNameController.dispose();
    accountNumberController.dispose();
    ifscController.dispose();
    upiController.dispose();
    super.dispose();
  }
}
