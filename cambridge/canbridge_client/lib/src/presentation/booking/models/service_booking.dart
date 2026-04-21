import 'package:flutter/material.dart';

enum ServiceType {
  airportPickup,
  ride,
  accommodation,
  paperService,
  otherServices,
}

extension ServiceTypeExtension on ServiceType {
  String get displayName {
    switch (this) {
      case ServiceType.airportPickup:
        return 'Airport Pickup';
      case ServiceType.ride:
        return 'Ride';
      case ServiceType.accommodation:
        return 'Accommodation';
      case ServiceType.paperService:
        return 'Paper Service';
      case ServiceType.otherServices:
        return 'Other Services';
    }
  }

  String get apiValue {
    switch (this) {
      case ServiceType.airportPickup:
        return 'airport pickup';
      case ServiceType.ride:
        return 'ride';
      case ServiceType.accommodation:
        return 'accommodation assistance';
      case ServiceType.paperService:
        return 'paper service';
      case ServiceType.otherServices:
        return 'other services';
    }
  }

  static ServiceType fromString(String value) {
    final lower = value.toLowerCase().trim();
    if (lower.contains('airport')) return ServiceType.airportPickup;
    if (lower.contains('ride')) return ServiceType.ride;
    if (lower.contains('accommodation') || lower.contains('rental')) {
      return ServiceType.accommodation;
    }
    if (lower.contains('paper')) return ServiceType.paperService;
    return ServiceType.otherServices;
  }
}

class LocationData {
  final String? address;
  final double? latitude;
  final double? longitude;

  LocationData({
    this.address,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        'address': address,
        'latitude': latitude,
        'longitude': longitude,
      };

  factory LocationData.fromJson(Map<String, dynamic> json) => LocationData(
        address: json['address'] as String?,
        latitude: (json['latitude'] as num?)?.toDouble(),
        longitude: (json['longitude'] as num?)?.toDouble(),
      );

  bool get isValid =>
      address != null &&
      address!.isNotEmpty &&
      latitude != null &&
      longitude != null;

  LocationData copyWith({
    String? address,
    double? latitude,
    double? longitude,
  }) =>
      LocationData(
        address: address ?? this.address,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
      );
}

class ServiceBooking {
  final String serviceId;
  final ServiceType serviceType;
  final DateTime? date;
  final TimeOfDay? time;
  final DateTime? startDate;
  final DateTime? checkInDate;
  final DateTime? checkOutDate;
  final LocationData? pickup;
  final LocationData? dropoff;
  final int? numberOfPassengers;
  final int? numberOfGuests;
  final List<String>? images;
  final List<String>? selectedAddOns;
  final List<String>? selectedPaperServices;
  final String? notes;
  final String? travelProofFile;
  final String? arrivalTime;
  final double price;

  ServiceBooking({
    required this.serviceId,
    required this.serviceType,
    this.date,
    this.time,
    this.startDate,
    this.arrivalTime,
    this.checkInDate,
    this.checkOutDate,
    this.pickup,
    this.dropoff,
    this.numberOfPassengers,
    this.numberOfGuests,
    this.images,
    this.selectedAddOns,
    this.selectedPaperServices,
    this.notes,
    this.travelProofFile,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
        'id': serviceId,
        'service_type': serviceType.displayName,
        'category_id': serviceType.apiValue,
        'date': date?.toIso8601String().split('T').first,
        'start_date': startDate?.toIso8601String().split('T').first,
        'time': time != null
            ? '${time!.hour.toString().padLeft(2, '0')}:${time!.minute.toString().padLeft(2, '0')}'
            : null,
        'check_in_date': checkInDate?.toIso8601String().split('T').first,
        'check_out_date': checkOutDate?.toIso8601String().split('T').first,
        'arrival_time': arrivalTime,
        'pickup': pickup?.toJson(),
        'dropoff': dropoff?.toJson(),
        'passengers_count': numberOfPassengers,
        'guests_count': numberOfGuests,
        'images': images,
        'selected_addons': selectedAddOns,
        'selected_paper_services': selectedPaperServices,
        'service_description': notes,
        'travel_proof': travelProofFile,
      };

  ServiceBooking copyWith({
    String? serviceId,
    ServiceType? serviceType,
    DateTime? date,
    TimeOfDay? time,
    DateTime? startDate,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    String? arrivalTime,
    LocationData? pickup,
    LocationData? dropoff,
    int? numberOfPassengers,
    int? numberOfGuests,
    List<String>? images,
    List<String>? selectedAddOns,
    List<String>? selectedPaperServices,
    String? notes,
    String? travelProofFile,
    double? price,
  }) =>
      ServiceBooking(
        serviceId: serviceId ?? this.serviceId,
        serviceType: serviceType ?? this.serviceType,
        date: date ?? this.date,
        time: time ?? this.time,
        startDate: startDate ?? this.startDate,
        checkInDate: checkInDate ?? this.checkInDate,
        checkOutDate: checkOutDate ?? this.checkOutDate,
        arrivalTime: arrivalTime ?? this.arrivalTime,
        pickup: pickup ?? this.pickup,
        dropoff: dropoff ?? this.dropoff,
        numberOfPassengers: numberOfPassengers ?? this.numberOfPassengers,
        numberOfGuests: numberOfGuests ?? this.numberOfGuests,
        images: images ?? this.images,
        selectedAddOns: selectedAddOns ?? this.selectedAddOns,
        selectedPaperServices: selectedPaperServices ?? this.selectedPaperServices,
        notes: notes ?? this.notes,
        travelProofFile: travelProofFile ?? this.travelProofFile,
        price: price ?? this.price,
      );
}
