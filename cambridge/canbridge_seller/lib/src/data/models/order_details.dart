import 'package:intl/intl.dart';

class OrdersDetails {
  int? id;
  String? title;
  String? description;
  String? startDate;
  String? endDate;
  String? status;
  String? totalPrice;
  List<TermsAndConditions>? termsAndConditions;
  Customer? customer;
  List<SubServices>? subServices;
  String? proof;
  String? travelProof;

  OrdersDetails(
      {this.id,
      this.title,
      this.description,
      this.startDate,
      this.endDate,
      this.status,
      this.totalPrice,
      this.termsAndConditions,
      this.customer,
      this.subServices,
      this.proof,
      this.travelProof});

  OrdersDetails.fromJson(Map<String, dynamic> json) {
    if (subServices != null && subServices!.isNotEmpty) {
  double calculatedTotal = 0;

  print("----- SubServices Prices -----");

  for (var sub in subServices!) {
    double price = double.tryParse(sub.price ?? '0') ?? 0;

    print("SubService: ${sub.title} -> Price: $price");

    calculatedTotal += price;
  }

  print("Calculated Total (sum of subservices): $calculatedTotal");

  // API total
  double apiTotal = double.tryParse(totalPrice ?? '0') ?? 0;

  print("API Total Price: $apiTotal");

  // Difference
  print("Difference (API - Calculated): ${apiTotal - calculatedTotal}");
}
    print(json['id']);
    id = json['id'];
    title = json['title'];
    description = json['description'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    status = json['status'];
    totalPrice = json['total_price'];
    if (json['terms_and_conditions'] != null) {
      termsAndConditions = <TermsAndConditions>[];
      json['terms_and_conditions'].forEach((v) {
        termsAndConditions!.add(TermsAndConditions.fromJson(v));
      });
    }
    customer =
        json['customer'] != null ? Customer.fromJson(json['customer']) : null;
    if (json['sub_services'] != null) {
      subServices = <SubServices>[];
      json['sub_services'].forEach((v) {
        subServices!.add(SubServices.fromJson(v));
      });
    }
    proof = json['proof'];
    travelProof = json['travel_proof'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['status'] = status;
    data['total_price'] = totalPrice;
    if (termsAndConditions != null) {
      data['terms_and_conditions'] =
          termsAndConditions!.map((v) => v.toJson()).toList();
    }
    if (customer != null) {
      data['customer'] = customer!.toJson();
    }
    if (subServices != null) {
      data['sub_services'] = subServices!.map((v) => v.toJson()).toList();
    }
    data['proof'] = proof;
    data['travel_proof'] = travelProof;
    return data;
  }
}

class TermsAndConditions {
  int? id;
  String? description;
  int? isAccepted;
  String? createdAt;

  TermsAndConditions(
      {this.id, this.description, this.isAccepted, this.createdAt});

  TermsAndConditions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    isAccepted = json['is_accepted'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['description'] = description;
    data['is_accepted'] = isAccepted;
    data['created_at'] = createdAt;
    return data;
  }
}

class Customer {
  int? id;
  String? fullName;
  String? profilePicture;
  String? publicPhoneNumber;

  Customer(
      {this.id, this.fullName, this.profilePicture, this.publicPhoneNumber});

  Customer.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullName = json['full_name'];
    profilePicture = json['profile_picture'];
    publicPhoneNumber = json['public_phone_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['full_name'] = fullName;
    data['profile_picture'] = profilePicture;
    data['public_phone_number'] = publicPhoneNumber;
    return data;
  }
}

class SubServices {
  int? id;
  String? title;
  String? description;
  String? status;
  String? price;
  Category? category;
  List<Milestones>? milestones;
  String? pickupAddress;
  double? pickupLatitude;
  double? pickupLongitude;
  String? dropoffAddress;
  double? dropoffLatitude;
  double? dropoffLongitude;
  String? flightNumber;
  String? flightAirline;
  String? flightDepartureAirport;
  String? flightDepartureIata;
  String? flightArrivalAirport;
  String? flightArrivalIata;
  String? flightStatus;
  String? flightDepartureTime;
  String? flightArrivalTime;
  String? flightTerminal;
  String? flightGate;
  String? travelProof;
  String? proof;

  SubServices(
      {this.id,
      this.title,
      this.description,
      this.status,
      this.price,
      this.category,
      this.milestones,
      this.pickupAddress,
      this.pickupLatitude,
      this.pickupLongitude,
      this.dropoffAddress,
      this.dropoffLatitude,
      this.dropoffLongitude,
      this.flightNumber,
      this.flightAirline,
      this.flightDepartureAirport,
      this.flightDepartureIata,
      this.flightArrivalAirport,
      this.flightArrivalIata,
      this.flightStatus,
      this.flightDepartureTime,
      this.flightArrivalTime,
      this.flightTerminal,
      this.flightGate,
      this.travelProof,
      this.proof});

  SubServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    price = json['price'];
    category =
        json['category'] != null ? Category.fromJson(json['category']) : null;
    if (json['milestones'] != null) {
      milestones = <Milestones>[];
      json['milestones'].forEach((v) {
        print(v);
        milestones!.add(Milestones.fromJson(v));
      });
    }
    pickupAddress = json['pickup_address'];
    pickupLatitude = json['pickup_latitude'] != null
        ? double.tryParse(json['pickup_latitude'])
        : null;
    pickupLongitude = json['pickup_longitude'] != null
        ? double.tryParse(json['pickup_longitude'])
        : null;
    dropoffAddress = json['dropoff_address'];
    dropoffLatitude = json['dropoff_latitude'] != null
        ? double.tryParse(json['dropoff_latitude'])
        : null;
    dropoffLongitude = json['dropoff_longitude'] != null
        ? double.tryParse(json['dropoff_longitude'])
        : null;
    
    final flight = json['flight'];
    if (flight != null) {
      flightNumber = flight['flight_number'];
      flightAirline = flight['airline'];
      flightDepartureAirport = flight['departure_airport'];
      flightDepartureIata = flight['departure_iata'];
      flightArrivalAirport = flight['arrival_airport'];
      flightArrivalIata = flight['arrival_iata'];
      flightStatus = flight['flight_status'];
      flightDepartureTime = flight['departure_time'];
      flightArrivalTime = flight['arrival_time'];
      flightTerminal = flight['terminal'];
      flightGate = flight['gate'];
    }
    travelProof = json['travel_proof'];
    proof = json['proof'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['price'] = price;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (milestones != null) {
      data['milestones'] = milestones!.map((v) => v.toJson()).toList();
    }
    
    if (flightNumber != null || flightAirline != null) {
      data['flight'] = {
        'flight_number': flightNumber,
        'airline': flightAirline,
        'departure_airport': flightDepartureAirport,
        'departure_iata': flightDepartureIata,
        'arrival_airport': flightArrivalAirport,
        'arrival_iata': flightArrivalIata,
        'flight_status': flightStatus,
        'departure_time': flightDepartureTime,
        'arrival_time': flightArrivalTime,
        'terminal': flightTerminal,
        'gate': flightGate,
      };
    }
    data['pickup_address'] = pickupAddress;
    data['pickup_latitude'] = pickupLatitude?.toString();
    data['pickup_longitude'] = pickupLongitude?.toString();
    data['dropoff_address'] = dropoffAddress;
    data['dropoff_latitude'] = dropoffLatitude?.toString();
    data['dropoff_longitude'] = dropoffLongitude?.toString();
    data['travel_proof'] = travelProof;
    data['proof'] = proof;
    return data;
  }

  bool get hasFlightInfo => flightNumber != null && flightNumber!.isNotEmpty;

  bool get isAirportService {
    final titleLower = title?.toLowerCase() ?? '';
    final categoryNameLower = category?.name?.toLowerCase() ?? '';
    return titleLower.contains('airport') || 
           categoryNameLower.contains('airport') ||
           titleLower.contains('pickup');
  }

  String? get travelProofImage {
    if (travelProof != null && travelProof!.isNotEmpty) {
      return travelProof;
    }
    if (proof != null && proof!.isNotEmpty) {
      return proof;
    }
    return null;
  }
}

class Category {
  int? id;
  String? name;

  Category({this.id, this.name});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}

class Proof {
  String? text;
  String? locationName;
  Coordinates? coordinates;
  String? proofFile;
  String? created;

  Proof({
    this.text,
    this.locationName,
    this.coordinates,
    this.proofFile,
  });

  Proof.fromJson(Map<String, dynamic> json) {
    text = json['text'];
    locationName = json['location_name'];
    coordinates = json['coordinates'] != null
        ? Coordinates.fromJson(json['coordinates'])
        : null;
    proofFile = json['proof_file'];
    created = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['text'] = text;
    data['location_name'] = locationName;
    if (coordinates != null) {
      data['coordinates'] = coordinates!.toJson();
    }
    data['proof_file'] = proofFile;
    return data;
  }
}

class Coordinates {
  String? latitude;
  String? longitude;

  Coordinates({this.latitude, this.longitude});

  Coordinates.fromJson(Map<String, dynamic> json) {
    latitude = json['latitude'];
    longitude = json['longitude'];
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

class Milestones {
  int? id;
  String? title;
  String? description;
  String? status;
  String? createdAt;
  DateTime? startDate;
  String? startTime;
  String? duration;
  DateTime? updatedAt;
  Proof? proof;

  Milestones({
    this.id,
    this.title,
    this.description,
    this.status,
    this.createdAt,
    this.startDate,
    this.startTime,
    this.duration,
    this.updatedAt,
    this.proof,
  });

  Milestones.fromJson(Map<String, dynamic> json) {
    print(json['id']);
    id = json['id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    createdAt = (json['created_at']);
    startDate = _parseDate(json['start_date']);
    startTime = json['start_time'];
    duration = json['duration']?.toString() ?? null;
    updatedAt = _parseDate(json['updated_at']);
    proof = json['proof'] != null ? Proof.fromJson(json['proof']) : null;
  }

  DateTime? _parseDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) {
      return null;
    }
    try {
      return DateTime.parse(dateString);
    } catch (e) {
      try {
        return DateFormat("dd-MM-yyyy").parse(dateString);
      } catch (_) {
        return null;
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['start_date'] = startDate;
    data['start_time'] = startTime;
    data['duration'] = duration;
    data['updated_at'] = updatedAt;

    return data;
  }
}
