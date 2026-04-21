class Orders {
  List<OrderModelbeta>? data;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;

  Orders(
      {this.data, this.currentPage, this.lastPage, this.perPage, this.total});

  Orders.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <OrderModelbeta>[];
      json['data'].forEach((v) {
        data!.add(OrderModelbeta.fromJson(v));
      });
    }
    currentPage = json['current_page'];
    lastPage = json['last_page'];
    perPage = json['per_page'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['current_page'] = currentPage;
    data['last_page'] = lastPage;
    data['per_page'] = perPage;
    data['total'] = total;
    return data;
  }
}

class OrderModelbeta {
  int? id;
  String? title;
  String? status;
  String? approvedDate;
  String? provider;
  String? Client;
  String? customerProfilePicture;
  String? startDate;
  String? endDate;
  String? price;
  String? orderTime;
  List<SubServiceModel>? subServices;
  bool? isUrgent;
  bool? isFromUrgent;

  OrderModelbeta(
      {this.id,
      this.title,
      this.Client,
      this.customerProfilePicture,
      this.status,
      this.approvedDate,
      this.provider,
      this.startDate,
      this.endDate,
      this.price,
      this.orderTime,
      this.subServices,
      this.isUrgent,
      this.isFromUrgent});

  OrderModelbeta.fromJson(Map<String, dynamic> json) {
    print(json);
    id = json['id'];
    Client = json['customer']['full_name'];
    customerProfilePicture = json['customer']['profile_picture'];
    title = json['title'];
    status = json['status'];
    approvedDate = json['approved_date'];
    provider = json['provider'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    price = json['price'];
    orderTime = json['order_time'];
    isUrgent = json['is_urgent'] ?? false;
    isFromUrgent = json['is_from_urgent'] ?? false;

    if (json['sub_services'] != null) {
      subServices ??= []; // Initialize if null
      for (var subService in json['sub_services']) {
        subServices!.add(SubServiceModel.fromJson(subService));
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['status'] = status;
    data['approved_date'] = approvedDate;
    data['provider'] = provider;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['price'] = price;
    data['order_time'] = orderTime;
    data['is_urgent'] = isUrgent;
    data['is_from_urgent'] = isFromUrgent;
    if (subServices != null) {
      data['sub_services'] = subServices!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubServiceModel {
  int? id;
  String? title;
  String? description;
  String? status;
  String? price;
  String? category;
  String? pickupAddress;
  double? pickupLatitude;
  double? pickupLongitude;
  String? dropoffAddress;
  double? dropoffLatitude;
  double? dropoffLongitude;
  String? serviceType;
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

  SubServiceModel(
      {this.id,
      this.title,
      this.description,
      this.status,
      this.price,
      this.category,
      this.pickupAddress,
      this.pickupLatitude,
      this.pickupLongitude,
      this.dropoffAddress,
      this.dropoffLatitude,
      this.dropoffLongitude,
      this.serviceType,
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
      this.flightGate});

  SubServiceModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    price = json['price']?.toString();
    category = json['category'] != null ? json['category']['name'] : null;
    pickupAddress = json['pickup_address'];
    pickupLatitude = json['pickup_latitude'] != null
        ? (json['pickup_latitude'] is double 
            ? json['pickup_latitude'] 
            : double.tryParse(json['pickup_latitude'].toString()))
        : null;
    pickupLongitude = json['pickup_longitude'] != null
        ? (json['pickup_longitude'] is double 
            ? json['pickup_longitude'] 
            : double.tryParse(json['pickup_longitude'].toString()))
        : null;
    dropoffAddress = json['dropoff_address'];
    dropoffLatitude = json['dropoff_latitude'] != null
        ? (json['dropoff_latitude'] is double 
            ? json['dropoff_latitude'] 
            : double.tryParse(json['dropoff_latitude'].toString()))
        : null;
    dropoffLongitude = json['dropoff_longitude'] != null
        ? (json['dropoff_longitude'] is double 
            ? json['dropoff_longitude'] 
            : double.tryParse(json['dropoff_longitude'].toString()))
        : null;
    serviceType = json['service_type'];
    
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
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['price'] = price;
    data['category'] = category;
    data['pickup_address'] = pickupAddress;
    data['pickup_latitude'] = pickupLatitude;
    data['pickup_longitude'] = pickupLongitude;
    data['dropoff_address'] = dropoffAddress;
    data['dropoff_latitude'] = dropoffLatitude;
    data['dropoff_longitude'] = dropoffLongitude;
    data['service_type'] = serviceType;
    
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
    
    return data;
  }

  bool get isAirportPickup {
    final titleLower = title?.toLowerCase() ?? '';
    final categoryLower = category?.toLowerCase() ?? '';
    final serviceTypeLower = serviceType?.toLowerCase() ?? '';
    return titleLower.contains('airport') || 
           categoryLower.contains('airport') ||
           serviceTypeLower.contains('airport') ||
           titleLower.contains('pickup');
  }

  bool get isRideService {
    final titleLower = title?.toLowerCase() ?? '';
    final categoryLower = category?.toLowerCase() ?? '';
    final serviceTypeLower = serviceType?.toLowerCase() ?? '';
    return titleLower.contains('ride') || 
           categoryLower.contains('ride') ||
           serviceTypeLower.contains('ride') ||
           titleLower.contains('tour') ||
           titleLower.contains('transport');
  }

  bool get hasFlightInfo => flightNumber != null && flightNumber!.isNotEmpty;
}
