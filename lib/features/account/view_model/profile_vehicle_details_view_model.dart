import 'package:flutter/material.dart';
import 'package:uber_type_driver/features/register/view_model/vehicle_details_view_model.dart';
import 'package:uber_type_driver/providers/view_model.dart';
import 'package:uber_type_driver/features/account/repo/profile_vehicle_details_repo.dart';
import 'package:uber_type_driver/services/web_api_services.dart';

class ProfileVehicleDetailsViewModel extends ViewModel {
  static const List<String> seatOptions = ['4', '6', '7+'];

  final ProfileVehicleDetailsRepo _repo = ProfileVehicleDetailsRepo();

  final TextEditingController makeModelController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController colourController = TextEditingController();
  final TextEditingController numberPlateController = TextEditingController();

  VehicleTypeOption _selectedVehicleType = VehicleTypeOption.car;
  String _selectedSeats = '4';
  String? _errorMessage;
  bool _isSaving = false;

  VehicleTypeOption get selectedVehicleType => _selectedVehicleType;
  String get selectedSeats => _selectedSeats;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;

  Future<void> loadVehicleDetails() async {
    try {
      final data = await _repo.getVehicleDetails();
      if (data['vehicle_model'] != null) {
        makeModelController.text = data['vehicle_model'].toString();
      }
      if (data['vehicle_year'] != null) {
        yearController.text = data['vehicle_year'].toString();
      }
      if (data['vehicle_color'] != null) {
        colourController.text = data['vehicle_color'].toString();
      }
      if (data['plate_number'] != null) {
        numberPlateController.text = data['plate_number'].toString();
      }
      final seats = data['seats']?.toString();
      if (seats != null && seatOptions.contains(seats)) {
        _selectedSeats = seats;
      }
      final typeStr = data['vehicle_type']?.toString().toLowerCase();
      if (typeStr != null) {
        for (final option in VehicleTypeOption.values) {
          if (option.name == typeStr) {
            _selectedVehicleType = option;
            break;
          }
        }
      }
      notifyListeners();
    } catch (_) {
      // Leave fields blank if no vehicle saved yet.
    }
  }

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

  Future<void> saveVehicleDetails(BuildContext context) async {
    if (_isSaving) return;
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
      _errorMessage = 'Please enter a valid 4-digit year';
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
    _isSaving = true;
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

      _isSaving = false;
      notifyListeners();

      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vehicle details updated'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      _isSaving = false;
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
