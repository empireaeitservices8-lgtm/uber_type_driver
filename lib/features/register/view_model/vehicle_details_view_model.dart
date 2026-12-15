import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/register/view/register_bank_details.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/register/repo/vehicle_details_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

enum VehicleTypeOption {
  car('Car', Icons.directions_car_outlined),
  auto('Auto', Icons.electric_rickshaw_outlined),
  bike('Bike', Icons.two_wheeler_outlined);

  final String label;
  final IconData icon;

  const VehicleTypeOption(this.label, this.icon);
}

class VehicleDetailsViewModel extends ViewModel {
  static const List<String> seatOptions = ['4', '6', '7+'];

  final VehicleDetailsRepo _repo = VehicleDetailsRepo();

  final TextEditingController makeModelController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController colourController = TextEditingController();
  final TextEditingController numberPlateController = TextEditingController();

  VehicleTypeOption _selectedVehicleType = VehicleTypeOption.car;
  String _selectedSeats = '4';
  String? _errorMessage;
  bool _isSubmitting = false;

  VehicleTypeOption get selectedVehicleType => _selectedVehicleType;
  String get selectedSeats => _selectedSeats;
  String? get errorMessage => _errorMessage;
  bool get isSubmitting => _isSubmitting;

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

  Future<void> onSubmitForReview(BuildContext context) async {
    if (_isSubmitting) return;
    final model = makeModelController.text.trim();
    final yearText = yearController.text.trim();
    final color = colourController.text.trim();
    final plate = numberPlateController.text.trim();
    final parsedYear = int.tryParse(yearText);

    if (model.isEmpty) {
      _errorMessage = 'Please enter your vehicle make and model';
      notifyListeners();
      return;
    }
    if (yearText.length < 4 || parsedYear == null) {
      _errorMessage = 'Please enter a valid 4-digit model year';
      notifyListeners();
      return;
    }
    if (color.isEmpty) {
      _errorMessage = 'Please enter your vehicle colour';
      notifyListeners();
      return;
    }
    if (plate.isEmpty) {
      _errorMessage = 'Please enter your number plate';
      notifyListeners();
      return;
    }

    _errorMessage = null;
    _isSubmitting = true;
    notifyListeners();

    try {
      await _repo.saveVehicleDetails(
        vehicleType: _selectedVehicleType.name,
        vehicleModel: model,
        vehicleYear: parsedYear,
        vehicleColor: color,
        plateNumber: plate,
        seats: _selectedSeats,
      );

      _isSubmitting = false;
      notifyListeners();

      if (!context.mounted) return;
      Navigator.pushNamed(context, RegisterBankDetailsScreen.routeName);
    } catch (e) {
      _isSubmitting = false;
      _errorMessage = WebAPIService.extractErrorMessage(e);
      notifyListeners();
    }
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
