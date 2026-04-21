import '../../../src/data/models/provider_model.dart';
import '../../../src/data/models/sub_service_model.dart';

class GigModel {
  final int id;
  final String title;
  final String description;
  final String providerSection;
  final String createdAt;
  final String status;
  final List<ServiceModelbeta> services;
  final ProviderModel provider;

  GigModel({
    required this.id,
    required this.title,
    required this.description,
    required this.providerSection,
    required this.createdAt,
    required this.status,
    required this.services,
    required this.provider,
  });

  factory GigModel.fromJson(Map<String, dynamic> json) {
    return GigModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      providerSection: json['provider_section'] ?? '',
      createdAt: json['created_at'] ?? '',
      status: json['status'] ?? '',
      services: (json['services'] as List<dynamic>)
          .map((item) => ServiceModelbeta.fromJson(item))
          .toList(),
      provider: ProviderModel.fromJson(json['provider']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'provider_section': providerSection,
      'created_at': createdAt,
      'status': status,
      'services': services.map((e) => e.toJson()).toList(),
      'provider': provider.toJson(),
    };
  }
}

class ServiceModelbeta {
  int? id;
  String? title;
  String? description;
  String? price;
  int? serviceCount;
  String? type;
  Category? category;
  String? createdAt;

  List<dynamic>? carRegistration;
  List<dynamic>? carPictures;
  int? passengersCount;
  double? pricePerKm;

  dynamic paperServicesData;
  bool? rideServiceIncluded;
  double? rideServiceHourlyRate;

  int? guestsCount;
  double? servicePricePerNight;
  List<dynamic>? roomPictures;

  /// New field for subservices
  Map<String, PaperServiceItem>? services;

  ServiceModelbeta({
    this.id,
    this.title,
    this.description,
    this.price,
    this.serviceCount,
    this.type,
    this.category,
    this.createdAt,
    this.carRegistration,
    this.carPictures,
    this.passengersCount,
    this.pricePerKm,
    this.paperServicesData,
    this.rideServiceIncluded,
    this.rideServiceHourlyRate,
    this.guestsCount,
    this.servicePricePerNight,
    this.roomPictures,
    this.services,
  });

  factory ServiceModelbeta.fromJson(Map<String, dynamic> json) {
    // Parse subservices if they exist
    Map<String, PaperServiceItem>? parsedServices;
    if (json['services'] != null && json['services'] is Map<String, dynamic>) {
      parsedServices = {};
      (json['services'] as Map<String, dynamic>).forEach((key, value) {
        parsedServices![key] = PaperServiceItem.fromJson(value);
      });
    }

    return ServiceModelbeta(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      price: json['price'].toString(),
      serviceCount: json['service_count'],
      type: json['type'],
      category:
          json['category'] != null ? Category.fromJson(json['category']) : null,
      createdAt: json['created_at'],
      carRegistration: json['car_registration'],
      carPictures: json['car_pictures'],
      passengersCount: json['passengers_count'],
      pricePerKm: json['price_per_km'] != null
          ? double.tryParse(json['price_per_km'].toString())
          : null,
      paperServicesData: json['paper_services_data'],
      rideServiceIncluded: json['ride_service_included'],
      rideServiceHourlyRate: json['ride_service_hourly_rate'] != null
          ? double.tryParse(json['ride_service_hourly_rate'].toString())
          : null,
      guestsCount: json['guests_count'],
      servicePricePerNight: json['service_price_per_night'] != null
          ? double.tryParse(json['service_price_per_night'].toString())
          : null,
      roomPictures: json['room_pictures'],
      services: parsedServices,
    );
  }

  Map<String, dynamic> toJson() {
    final data = {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'service_count': serviceCount,
      'type': type,
      'category': category?.toJson(),
      'created_at': createdAt,
      'car_registration': carRegistration,
      'car_pictures': carPictures,
      'passengers_count': passengersCount,
      'price_per_km': pricePerKm,
      'paper_services_data': paperServicesData,
      'ride_service_included': rideServiceIncluded,
      'ride_service_hourly_rate': rideServiceHourlyRate,
      'guests_count': guestsCount,
      'service_price_per_night': servicePricePerNight,
      'room_pictures': roomPictures,
    };

    if (services != null) {
      data['services'] =
          services!.map((key, value) => MapEntry(key, value.toJson()));
    }

    return data;
  }
}

class Category {
  final int id;
  final String name;
  final String type;

  Category({
    required this.id,
    required this.name,
    required this.type,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      type: json['type'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
    };
  }
}

class PaperServiceItem {
  String? selected;
  String? price;

  PaperServiceItem({this.selected, this.price});

  factory PaperServiceItem.fromJson(Map<String, dynamic> json) {  print("📄 PaperServiceItem.fromJson CALLED");
    print("RAW JSON: $json");
    return PaperServiceItem(
      selected: json['selected'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'selected': selected,
      'price': price,
    };
  }
}

class ProviderModel {
  final int id;
  final String fullName;
  final String? profilePicture;
  final String? publicPhoneNumber;
  final double? feedbackAvgRating;

  ProviderModel({
    required this.id,
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
    this.feedbackAvgRating,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
      feedbackAvgRating: json['feedbackAvgRating'] != null
          ? double.tryParse(json['feedbackAvgRating'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'profile_picture': profilePicture,
      'public_phone_number': publicPhoneNumber,
      'feedbackAvgRating': feedbackAvgRating,
    };
  }
}

extension GigModelExtensions on GigModel {
  double get totalServicesPrice {
    double total = 0.0;

    for (var service in services) {
      // If price is a string, try to parse it
      double servicePrice = 0.0;

      if (service.price != null) {
        servicePrice = double.tryParse(service.price.toString()) ?? 0.0;
      }

      // Multiply by count if available
      if (service.serviceCount != null && service.serviceCount! > 0) {
        servicePrice *= service.serviceCount!;
      }

      total += servicePrice;
    }

    return total;
  }
}
