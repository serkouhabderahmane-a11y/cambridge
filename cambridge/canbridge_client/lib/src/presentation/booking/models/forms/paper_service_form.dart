import 'package:flutter/material.dart';
import 'base_form_model.dart';
import '../service_booking.dart';

class PaperServiceFormData extends BaseFormModel {
  DateTime? startDate;
  LocationData? cityOfResidence;
  List<String> availableServices;
  List<int> selectedServiceIndexes;
  List<String> addOns;
  final TextEditingController addOnController = TextEditingController();

  PaperServiceFormData({
    this.startDate,
    this.cityOfResidence,
    List<String>? availableServices,
    List<int>? selectedServiceIndexes,
    List<String>? addOns,
  })  : availableServices = availableServices ?? _defaultPaperServices,
        selectedServiceIndexes = selectedServiceIndexes ?? [],
        addOns = addOns ?? [];

  static const List<String> _defaultPaperServices = [
    'Visa Application',
    'Work Permit',
    'Study Permit',
    'Permanent Residence',
    'Travel Document',
    'Other Immigration Document',
  ];

  Map<String, String> _errors = {};

  @override
  Map<String, String> get errors => Map.unmodifiable(_errors);

  @override
  bool get isValid => _validate().isValid;

  FormValidationResult _validate() {
    _errors = {};

    if (startDate == null) {
      _errors['date'] = 'Please select a start date';
    } else if (startDate!.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
      _errors['date'] = 'Date cannot be in the past';
    }

    if (cityOfResidence == null) {
      _errors['city'] = 'City of residence is required';
    } else if (!cityOfResidence!.isValid) {
      _errors['city'] = 'Invalid city location';
    }

    if (selectedServiceIndexes.isEmpty) {
      _errors['services'] = 'Please select at least one paper service';
    }

    return FormValidationResult(
      isValid: _errors.isEmpty,
      errors: _errors,
    );
  }

  @override
  void clearErrors() {
    _errors = {};
  }

  List<String> get selectedServices =>
      selectedServiceIndexes.map((i) => availableServices[i]).toList();

  void addCustomAddOn(String addOn) {
    if (addOn.trim().isNotEmpty && !addOns.contains(addOn.trim())) {
      addOns.add(addOn.trim());
      addOnController.clear();
    }
  }

  void removeAddOn(String addOn) {
    addOns.remove(addOn);
  }

  ServiceBooking toServiceBooking(String serviceId, double price) {
    return ServiceBooking(
      serviceId: serviceId,
      serviceType: ServiceType.paperService,
      startDate: startDate,
      dropoff: cityOfResidence,
      selectedPaperServices: selectedServices,
      notes: addOns.isNotEmpty ? 'Additional: ${addOns.join(", ")}' : null,
      price: price,
    );
  }

  @override
  Map<String, dynamic> toJson() => {
        'start_date': startDate?.toIso8601String(),
        'city': cityOfResidence?.toJson(),
        'selected_services': selectedServices,
        'additional_notes': addOns,
      };

  PaperServiceFormData copyWith({
    DateTime? startDate,
    LocationData? cityOfResidence,
    List<String>? availableServices,
    List<int>? selectedServiceIndexes,
    List<String>? addOns,
  }) =>
      PaperServiceFormData(
        startDate: startDate ?? this.startDate,
        cityOfResidence: cityOfResidence ?? this.cityOfResidence,
        availableServices: availableServices ?? this.availableServices,
        selectedServiceIndexes: selectedServiceIndexes ?? this.selectedServiceIndexes,
        addOns: addOns ?? this.addOns,
      );
}
