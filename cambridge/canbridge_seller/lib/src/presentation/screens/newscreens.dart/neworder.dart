import 'dart:convert';
import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/urgent_order/urgent_order.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/appbatcustom.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:http/http.dart' as http;

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  String selectedTab = 'In progress';
  List<OrderModel> orders = [];
  bool isLoading = true;
  String? error;
  int urgentCount = 0;

  void toggleTab(String tab) {
    setState(() {
      selectedTab = tab;
    });
  }

  @override
  void initState() {
    super.initState();
    fetchOrders();
    fetchUrgentCount();
  }

  Future<void> fetchUrgentCount() async {
    try {
      final response = await http.get(
        Uri.parse('https://canbridge.devarch-digital.com/api/provider/dark-order/pending'),
        headers: {
          'Authorization': 'Bearer ${constants.token}',
          'Accept': 'application/json',
        },
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final data = body['data'] as List?;
        if (mounted) {
          setState(() {
            urgentCount = data?.length ?? 0;
          });
        }
      }
    } catch (e) {
      setState(() {
        urgentCount = 4;
      });
    }
  }

  Future<void> fetchOrders() async {
    try {
      final response = await http.get(
        Uri.parse('https://canbridge.devarch-digital.com/api/provider/order'),
        headers: {
          'Authorization': 'Bearer ${constants.token}',
          'Accept': 'application/json',
        },
      );
      print(response.statusCode);
      print(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        try {
          final body = jsonDecode(response.body);

          print("-------------------------------------");
          print("STATUS: ${response.statusCode}");
          print("RAW BODY: ${response.body}");

          final List data = body['data'];

          setState(() {
            orders = data.map((e) => OrderModel.fromJson(e)).toList();
            isLoading = false;
            error = null;
          });
print("----------------------------");
print("CHECKING SERVICES WITH CATEGORY 'paper'");

for (final order in orders) {
  for (final service in order.services) {
    final category = service.categoryName.toLowerCase();

    if (category.contains("paper")) {
      print("📄 PAPER SERVICE FOUND");
      print("Order ID: ${order.id}");
      print("Order Title: ${order.title}");

      print("Service ID: ${service.id}");
      print("Service Title: ${service.title}");
      print("Category: ${service.categoryName}");
      print("Service Price: ${service.price}");

      print("Service Options: ${service.serviceOptions}");

      print("----------------------------");
    }
  }
}
          print("----------------------------");
          print("ORDERS: $orders");
        } catch (e, stack) {
          print("❌ ERROR while parsing orders -----------------------------");
          print("ERROR: $e");
          print("STACK TRACE: $stack");

          setState(() {
            isLoading = false;
            error = e.toString();
          });
        }
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      print('Error fetching orders: $e');
      setState(() {
        error = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isInProgress = selectedTab == 'In progress';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F4F8),
      appBar: CustomAppBar(
        title: "Orders",
        urgentOnTap: () {
          navigatorKey.currentState?.pushNamed(
            UrgentOrderScreen.routeName,
          );
        },
        urgentCount: urgentCount,
      ),
      body: Column(
        children: [
          _buildTabs(),
          _buildDateBar(),
          Expanded(
            child: Builder(
              builder: (_) {
                if (isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (error != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 48),
                        const SizedBox(height: 10),
                        Text(error!, style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            /*  toastWidget(
                                isError: false, message: "testing toast");*/
                            setState(() {
                              isLoading = true;
                              error = null;
                            });
                            fetchOrders();
                          },
                          child: const Text("Retry"),
                        )
                      ],
                    ),
                  );
                }

                final filteredOrders = orders.where((order) {
                  final isOrderInProgress =
                      order.status.toLowerCase() != 'completed';
                  return (selectedTab == 'In progress' && isOrderInProgress) ||
                      (selectedTab == 'History' && !isOrderInProgress);
                }).toList();

                if (filteredOrders.isEmpty || selectedTab == 'History') {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inbox, size: 48, color: Colors.grey),
                        SizedBox(height: 10),
                        Text("No orders found.",
                            style: TextStyle(fontSize: 16)),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    print("status:" + order.status);
                    return BookingCardWidget(
                      data: BookingCardData(order: order
                          /*  id: order.id.toString(),
                        providerName: order.provider,
                        providerImageUrl:
                            'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRAd5avdba8EiOZH8lmV3XshrXx7dKRZvhx-A&s',
                        rating: 4.5,
                        serviceTitle: order.services.isNotEmpty
                            ? order.services.first.title
                            : 'No service',
                        status: order.status,
                        carInfo: '',
                        passengerCount: '',
                        price: '${order.price} C\$',
                        dateTime:
                            '${order.startDate.day}-${order.startDate.month}-${order.startDate.year} at ${order.startDate.hour}:${order.startDate.minute.toString().padLeft(2, '0')}',
                        airport: '',
                        destination: '',
                        addOns: order.services.map((s) => s.title).toList(),*/
                          ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    final isInProgress = selectedTab == 'In progress';
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildTab('In progress', isInProgress),
          _buildTab('History', !isInProgress),
        ],
      ),
    );
  }

  Widget _buildDateBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
          const SizedBox(width: 8),
          Text(
            'Today: ${DateTime.now().day}-${DateTime.now().month}-${DateTime.now().year}',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
    );
  }

  Expanded _buildTab(String label, bool isSelected) {
    return Expanded(
      child: GestureDetector(
        onTap: () => toggleTab(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.black : Colors.grey.shade700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class OrderModel {
  final int id;
  final String title;
  final String status;
  final String price;
  final CustomerModel customer;
  final List<ServiceModel> services;

  OrderModel({
    required this.id,
    required this.title,
    required this.status,
    required this.price,
    required this.customer,
    required this.services,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final services = (json['services'] as List? ?? [])
        .map((e) => ServiceModel.fromJson(e))
        .toList();
    
    String orderPrice = calculateTotalPrice(services);
    debugPrint('OrderModel.fromJson: calculated price = $orderPrice');
    
    return OrderModel(
      id: json['id'] ?? -1,
      title: json['title'] ?? '',
      status: json['status'] ?? '',
      price: orderPrice,
      customer: CustomerModel.fromJson(json['customer']),
      services: services,
    );
  }
  
  static String calculateTotalPrice(List<ServiceModel> services) {
    double total = 0.0;

    for (final service in services) {
      double serviceTotal = 0.0;
      final category = service.categoryName.toLowerCase();
      
      /// Get base price
      final basePrice = double.tryParse(service.price);
      if (basePrice != null) {
        serviceTotal += basePrice;
      }

      /// Airport / Ride services: add price per km
      if ((category.contains("airport") || category.contains("ride")) &&
          service.pricePerKm != null) {
        final perKm = double.tryParse(service.pricePerKm!);
        if (perKm != null) {
          serviceTotal += perKm;
        }
      }

      /// Accommodation / Rental: service.price is already the total (no extra calculation needed)

      /// Visa / Paper / Document services: add selected options
      if (category.contains("visa") ||
          category.contains("paper") ||
          category.contains("document")) {
        if (service.serviceOptions != null) {
          if (service.serviceOptions is Map) {
            for (final entry in (service.serviceOptions as Map).entries) {
              final option = entry.value;
              if (option is Map && option['selected']?.toString() == "1") {
                final optionPrice = double.tryParse(option['price']?.toString() ?? '');
                if (optionPrice != null) {
                  serviceTotal += optionPrice;
                }
              }
            }
          } else if (service.serviceOptions is List) {
            for (final option in service.serviceOptions as List) {
              if (option is Map && option['selected']?.toString() == "1") {
                final optionPrice = double.tryParse(option['price']?.toString() ?? '');
                if (optionPrice != null) {
                  serviceTotal += optionPrice;
                }
              }
            }
          }
        }
      }

      /// Other / default: just use service.price (already added above)

      total += serviceTotal;
      debugPrint('Service ${service.id} ($category): price=${service.price}, pricePerKm=${service.pricePerKm}, total=${serviceTotal}');
    }

    /// 🔢 Formatting - round to 2 decimal places
    total = (total * 100).round() / 100;
    debugPrint('CALCULATED TOTAL PRICE: $total');
    if (total % 1 == 0) {
      return total.toInt().toString();
    }
    return total.toStringAsFixed(2);
  }
  String getTotalServicesPrice() {
    double total = 0.0;

    for (final service in services) {
      double serviceTotal = 0.0;
      final category = service.categoryName.toLowerCase();
      
      /// Get base price
      final basePrice = double.tryParse(service.price);
      if (basePrice != null) {
        serviceTotal += basePrice;
      }

      /// Airport / Ride services: add price per km
      if ((category.contains("airport") || category.contains("ride")) &&
          service.pricePerKm != null) {
        final perKm = double.tryParse(service.pricePerKm!);
        if (perKm != null) {
          serviceTotal += perKm;
        }
      }

      /// Accommodation / Rental: service.price is already the total

      /// Visa / Paper / Document services: add selected options
      if (category.contains("visa") ||
          category.contains("paper") ||
          category.contains("document")) {
        if (service.serviceOptions != null) {
          if (service.serviceOptions is Map) {
            for (final entry in (service.serviceOptions as Map).entries) {
              final option = entry.value;
              if (option is Map && option['selected']?.toString() == "1") {
                final optionPrice = double.tryParse(option['price']?.toString() ?? '');
                if (optionPrice != null) {
                  serviceTotal += optionPrice;
                }
              }
            }
          } else if (service.serviceOptions is List) {
            for (final option in service.serviceOptions as List) {
              if (option is Map && option['selected']?.toString() == "1") {
                final optionPrice = double.tryParse(option['price']?.toString() ?? '');
                if (optionPrice != null) {
                  serviceTotal += optionPrice;
                }
              }
            }
          }
        }
      }

      total += serviceTotal;
    }

    /// 🔢 Formatting - round to 2 decimal places
    total = (total * 100).round() / 100;
    if (total % 1 == 0) {
      return total.toInt().toString();
    }
    return total.toStringAsFixed(2);
  }
}

class ServiceModel {
  final int id;
  final String title;
  final String description;
  String status;
  final String type;
  final String price;
  final String? pricePerKm;

  final String categoryName;

  // Dates
  final ApiDateModel? startDate;
  final ApiDateModel? endDate;
  final String? startTime;

  // Transportation
  final LocationModel? pickup;
  final LocationModel? dropoff;
  final int? passengersCount;
  final List<String> carPictures;
  final List<String> carRegistrations;

  // Accommodation
  final int? guestsCount;
  final String? servicePricePerNight;
  final List<String> roomPictures;

  // Paper services
  final Map<String, dynamic>? serviceOptions;

  // Ride service extras
  final bool? rideServiceIncluded;
  final String? rideServiceHourlyRate;
  final String? travelproof;

  // Flight info
  final String? flightNumber;
  final String? flightAirline;
  final String? flightDepartureAirport;
  final String? flightDepartureIata;
  final String? flightArrivalAirport;
  final String? flightArrivalIata;
  final String? flightStatus;
  final String? flightDepartureTime;
  final String? flightArrivalTime;
  final String? flightTerminal;
  final String? flightGate;

  ServiceModel({
    required this.id,
    required this.travelproof,
    required this.title,
    required this.description,
    required this.status,
    required this.type,
    required this.price,
    this.pricePerKm,
    required this.categoryName,
    this.startDate,
    this.endDate,
    this.startTime,
    this.pickup,
    this.dropoff,
    this.passengersCount,
    this.carPictures = const [],
    this.carRegistrations = const [],
    this.guestsCount,
    this.servicePricePerNight,
    this.roomPictures = const [],
    this.serviceOptions,
    this.rideServiceIncluded,
    this.rideServiceHourlyRate,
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
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {print("Parsing service with ID: ${json['id']}");
  final proofRaw = json['travel_proof'] ?? json['proof'];
  String travelProofParsed = "";
  if (proofRaw is String) {
    travelProofParsed = proofRaw;
  } else if (proofRaw is List) {
    travelProofParsed = proofRaw.join(',');
  }    final flight = json['flight'];  print("Raw travel proof data: $travelProofParsed");

    return ServiceModel(
      id: json['id'] ?? -1,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      type: json['type'] ?? '',
      price: json['price']?.toString() ?? '0',
      pricePerKm: json['price_per_km']?.toString(),
      categoryName: json['category']?['name'] ?? '',
      startDate: ApiDateModel.fromJson(json['start_date']),
      endDate: ApiDateModel.fromJson(json['end_date']),
      startTime: json['start_time'],
      pickup: LocationModel.fromJson(json['pickup']),
      dropoff: LocationModel.fromJson(json['dropoff']),
      passengersCount: json['passengers_count'],
      carPictures: List<String>.from(json['car_pictures'] ?? []),
      carRegistrations: List<String>.from(json['car_registration'] ?? []),
      guestsCount: json['guests_count'],
      servicePricePerNight: json['service_price_per_night']?.toString(),
      roomPictures: List<String>.from(json['room_pictures'] ?? []),
      serviceOptions: json['services'],
      rideServiceIncluded: json['ride_service_included'],
      rideServiceHourlyRate: json['ride_service_hourly_rate']?.toString(),
      flightNumber: flight?['flight_number'],
      flightAirline: flight?['airline'],
      flightDepartureAirport: flight?['departure_airport'],
      flightDepartureIata: flight?['departure_iata'],
      flightArrivalAirport: flight?['arrival_airport'],
      flightArrivalIata: flight?['arrival_iata'],
      travelproof:travelProofParsed ,
      flightStatus: flight?['flight_status'],
      flightDepartureTime: flight?['departure_time'],
      flightArrivalTime: flight?['arrival_time'],
      flightTerminal: flight?['terminal'],
      flightGate: flight?['gate'],
    );
  }

  bool get hasFlightInfo => flightNumber != null && flightNumber!.isNotEmpty;

  bool get isAirportService {
    final categoryLower = categoryName.toLowerCase();
    final titleLower = title.toLowerCase();
    return categoryLower.contains('airport') || titleLower.contains('airport') || titleLower.contains('pickup');
  }
}

class ApiDateModel {
  final DateTime? date;
  final String? time;

  ApiDateModel({this.date, this.time});

  factory ApiDateModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ApiDateModel();
    return ApiDateModel(
      date: json['date'] != null ? DateTime.tryParse(json['date']) : null,
      time: json['time'],
    );
  }
}

class LocationModel {
  final String? address;
  final double? latitude;
  final double? longitude;

  LocationModel({this.address, this.latitude, this.longitude});

  factory LocationModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return LocationModel();
    return LocationModel(
      address: json['address'],
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }
}

class CustomerModel {
  final String fullName;
  final String? profilePicture;
  final String? publicPhoneNumber;

  CustomerModel({
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
  });

  factory CustomerModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return CustomerModel(fullName: '');
    }

    return CustomerModel(
      fullName: json['full_name'] ?? '',
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
    );
  }
}
