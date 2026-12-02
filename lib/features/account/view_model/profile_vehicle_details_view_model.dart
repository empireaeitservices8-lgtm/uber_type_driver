import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/register/view_model/vehicle_details_view_model.dart';
import 'package:uber_type_driver/providers/view_model.dart';

class ProfileVehicleDetailsViewModel extends ViewModel {
  static const List<String> seatOptions = ['4', '6', '7+'];

  final TextEditingController makeModelController =
      TextEditingController(text: 'Toyota Camry');
  final TextEditingController yearController =
      TextEditingController(text: '2022');
  final TextEditingController colourController =
      TextEditingController(text: 'White');
  final TextEditingController numberPlateController =
      TextEditingController(text: 'KL 11 AB 1234');

  VehicleTypeOption _selectedVehicleType = VehicleTypeOption.car;
  String _selectedSeats = '4';
  String? _errorMessage;

  VehicleTypeOption get selectedVehicleType => _selectedVehicleType;
  String get selectedSeats => _selectedSeats;
  String? get errorMessage => _errorMessage;

  void selectVehicleType(VehicleTypeOption type) {
    if (_selectedVehicleType == type) return;
    _selectedVehicleType = type;
    notifyListeners();
  }

  void selectSeats(String seats) {
    if (_selectedSeats == seats) return;
    _selectedSeats = seats;
    notifyListeners();
  }

  void onFieldChanged(String _) {
    if (_errorMessage != null) {
      _errorMessage = null;
      notifyListeners();
    }
  }

  void saveVehicleDetails(BuildContext context) {
    if (makeModelController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your vehicle make and model';
      notifyListeners();
      return;
    }
    if (yearController.text.trim().length < 4) {
      _errorMessage = 'Please enter a valid 4-digit year';
      notifyListeners();
      return;
    }
    if (colourController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your vehicle colour';
      notifyListeners();
      return;
    }
    if (numberPlateController.text.trim().isEmpty) {
      _errorMessage = 'Please enter your number plate';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    notifyListeners();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Vehicle details updated'),
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    makeModelController.dispose();
    yearController.dispose();
    colourController.dispose();
    numberPlateController.dispose();
    super.dispose();
  }
}
