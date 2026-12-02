import 'package:flutter/material.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class BankDetailsViewModel extends ViewModel {
  final TextEditingController holderNameController =
      TextEditingController(text: 'Daniel Kurian');
  final TextEditingController accountNumberController =
      TextEditingController(text: '•••• •••• 6721');
  final TextEditingController ifscController =
      TextEditingController(text: 'HDFC0001234');
  final TextEditingController upiController =
      TextEditingController(text: 'daniel@upi');

  bool _isPrimaryAccount = true;

  bool get isPrimaryAccount => _isPrimaryAccount;

  void setPrimaryAccount(bool value) {
    if (_isPrimaryAccount == value) return;
    _isPrimaryAccount = value;
    notifyListeners();
  }

  void saveBankDetails(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Bank details saved securely'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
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
