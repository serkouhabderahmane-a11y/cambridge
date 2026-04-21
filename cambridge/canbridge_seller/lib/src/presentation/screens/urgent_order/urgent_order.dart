import 'dart:developer' as developer;
import 'dart:math' as math;

import 'package:canbridge_seller_clean/src/data/models/order_history_model.dart';
import 'package:canbridge_seller_clean/src/data/repository/api_repository.dart';
import 'package:canbridge_seller_clean/src/data/repository_impl/api_repository_impl.dart';
import 'package:canbridge_seller_clean/src/domain/services/order_servics.dart';
import 'package:canbridge_seller_clean/src/domain/services_impl/order_services_impl.dart';
import 'package:canbridge_seller_clean/src/domain/services_impl/location_services_impl.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/drawer/drawer.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../widgets/cover.dart';
import '../../widgets/heading.dart';
import '../../widgets/toast.dart';

class UrgentOrderScreen extends StatefulWidget {
  static const routeName = "/Urgent-Order-Screen";

  const UrgentOrderScreen({super.key});

  @override
  _UrgentOrderScreenState createState() => _UrgentOrderScreenState();
}

class _UrgentOrderScreenState extends State<UrgentOrderScreen> {
  final ApiRepository apiRepository = ApiRepositoryImpl();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String tab = "Urgent Order";
  late OrderServices orderServices;
  final LocationServicesImpl _locationService = LocationServicesImpl();

  List<OrderModelbeta> urgentOrders = [];
  bool isLoading = true;
  double? currentLatitude;
  double? currentLongitude;

  @override
  void initState() {
    super.initState();
    orderServices = OrderServicesImpl(apiRepository: ApiRepositoryImpl());
    _getCurrentLocation();
    getOrders();
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await _locationService.getCurrentPosition();
      setState(() {
        currentLatitude = position.latitude;
        currentLongitude = position.longitude;
      });
    } catch (e) {
      print("Error getting location: $e");
    }
  }

  double calculateDistanceKm(double lat1, double lon1, double lat2, double lon2) {
    const double R = 6371;
    final double dLat = _deg2rad(lat2 - lat1);
    final double dLon = _deg2rad(lon2 - lon1);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_deg2rad(lat1)) *
            math.cos(_deg2rad(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return R * c;
  }

  double _deg2rad(double deg) => deg * (math.pi / 180);

  Future<void> getOrders() async {
    try {
      final response = await apiRepository.get(
        url: "/provider/dark-order/pending",
        haveToken: true,
      );
      print(response);
      if (response != null && response["data"] != null && (response["data"] as List).isNotEmpty) {
        developer.log("Orders fetched successfully", name: "Order Fetch");

        setState(() {
          urgentOrders = List<OrderModelbeta>.from(
            response["data"].map((order) {
              final orderModel = OrderModelbeta.fromJson(order);
              orderModel.isUrgent = true;
              return orderModel;
            }),
          );
        });
      } else {
        loadDemoData();
      }
    } catch (e) {
      print("Error fetching orders: $e");
      loadDemoData();
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void loadDemoData() {
    setState(() {
      urgentOrders = [
        OrderModelbeta(
          id: 1,
          title: "Airport Transfer - VIP Service",
          Client: "John Smith",
          customerProfilePicture: "https://ui-avatars.com/api/?name=John+Smith&background=random&color=fff&size=128",
          status: "pending",
          startDate: "2026-03-14",
          endDate: "2026-03-14",
          price: "150.00",
          orderTime: "12:45 PM",
          isUrgent: true,
          subServices: [
            SubServiceModel(
              id: 1, 
              title: "Airport Pickup", 
              price: "75.00", 
              category: "Airport",
              pickupAddress: "Toronto Pearson International Airport",
              pickupLatitude: 43.6777,
              pickupLongitude: -79.6248,
              serviceType: "Airport Pickup",
            ),
          
          ],
        ),
        OrderModelbeta(
          id: 2,
          title: "City Tour Package",
          Client: "Sarah Johnson",
          customerProfilePicture: "https://ui-avatars.com/api/?name=Sarah+Johnson&background=random&color=fff&size=128",
          status: "pending",
          startDate: "2026-03-15",
          endDate: "2026-03-15",
          price: "250.00",
          orderTime: "03:30 PM",
          isUrgent: true,
          subServices: [
            SubServiceModel(
              id: 3, 
              title: "Ride Service", 
              price: "150.00", 
              category: "Tour",
              pickupAddress: "CN Tower",
              pickupLatitude: 43.6425,
              pickupLongitude: -79.3892,
              dropoffAddress: "Royal Ontario Museum",
              dropoffLatitude: 43.6677,
              dropoffLongitude: -79.3947,
              serviceType: "Ride Service",
            ),
            SubServiceModel(id: 4, title: "Photo Stops", price: "100.00", category: "Photo"),
          ],
        ),
        OrderModelbeta(
          id: 3,
          title: "Emergency Medical Transport",
          Client: "Mike Wilson",
          customerProfilePicture: "https://ui-avatars.com/api/?name=Mike+Wilson&background=random&color=fff&size=128",
          status: "pending",
          startDate: "2026-03-13",
          endDate: "2026-03-13",
          price: "320.00",
          orderTime: "09:15 AM",
          isUrgent: true,
          subServices: [
            SubServiceModel(
              id: 5, 
              title: "Airport Transport", 
              price: "200.00", 
              category: "Medical",
              pickupAddress: "123 Hospital Ave",
              pickupLatitude: 43.6532,
              pickupLongitude: -79.3832,
              dropoffAddress: "456 Recovery Lane",
              dropoffLatitude: 43.6895,
              dropoffLongitude: -79.4523,
              serviceType: "Ride Service",
            ),
          ],
        ),
        OrderModelbeta(
          id: 4,
          title: "Wedding Guest Transport",
          Client: "Emily Davis",
          customerProfilePicture: "https://ui-avatars.com/api/?name=Emily+Davis&background=random&color=fff&size=128",
          status: "pending",
          startDate: "2026-03-20",
          endDate: "2026-03-20",
          price: "450.00",
          orderTime: "06:00 PM",
          isUrgent: true,
          subServices: [
            SubServiceModel(id: 7, title: "Aiport pickup", price: "350.00", category: "Wedding"),
          ],
        ),
      ];
    });
  }

  Future<void> acceptOrder(int orderId) async {
    try {
      setState(() {
        isLoading = true;
      });
      
      final response = await apiRepository.post(
        url: "/provider/dark-order/accept",
        body: {"order_id": orderId},
        haveToken: true,
      );
      
      if (response != null && response['success'] == true) {
        toastWidget(message: "Order accepted successfully!", isError: false);
        
        setState(() {
          urgentOrders.removeWhere((order) => order.id == orderId);
        });
        
        navigatorKey.currentState?.pushReplacementNamed(
          UrgentOrderScreen.routeName,
        );
      } else {
        toastWidget(message: response?['message'] ?? "Failed to accept order", isError: true);
      }
    } catch (e) {
      print("Error accepting order: $e");
      toastWidget(message: "Error accepting order", isError: true);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> refuseOrder(int orderId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Refuse Order"),
        content: const Text("Are you sure you want to refuse this order?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Refuse", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      setState(() {
        isLoading = true;
      });
      
      final response = await apiRepository.post(
        url: "/provider/dark-order/refuse",
        body: {"order_id": orderId},
        haveToken: true,
      );
      
      if (response != null && response['success'] == true) {
        toastWidget(message: "Order refused successfully!", isError: false);
        
        setState(() {
          urgentOrders.removeWhere((order) => order.id == orderId);
        });
      } else {
        toastWidget(message: response?['message'] ?? "Failed to refuse order", isError: true);
      }
    } catch (e) {
      print("Error refusing order: $e");
      toastWidget(message: "Error refusing order", isError: true);
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: ColorConstants().screenColor,
      drawer:
          DrawerWidget(tab: tab, updateTab: (val) => setState(() => tab = val)),
      body: CoverWidget(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(constants.responsivePadding20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  InkWell(
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                    child: SvgPicture.asset("assets/svgs/menu_icon.svg"),
                  ),
                  HeadingWidget(
                    title: 'Urgent Orders',
                    color: ColorConstants().secondaryColor,
                  ),
                  const SizedBox(),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? Center(
                      child: CircularProgressIndicator(
                          color: ColorConstants().primaryColor))
                  : urgentOrders.isEmpty
                      ? Center(
                          child: Container(
                            height: MediaQuery.of(context).size.height * 0.7,
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  "assets/images/no data.png",
                                  width:
                                      MediaQuery.of(context).size.width * 0.6,
                                  fit: BoxFit.cover,
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  "No urgent orders available.",
                                  style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w600),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                        : ListView.builder(
                          padding: EdgeInsets.symmetric(
                              horizontal: constants.responsivePadding20),
                          itemCount: urgentOrders.length,
                          itemBuilder: (context, index) {
                            final order = urgentOrders[index];
                            return Column(
                              children: [
                                UrgentOrderCard(
                                  orderModel: order,
                                  onAccept: () => acceptOrder(order.id!),
                                  onRefuse: () => refuseOrder(order.id!),
                                  currentLatitude: currentLatitude,
                                  currentLongitude: currentLongitude,
                                  calculateDistanceKm: calculateDistanceKm,
                                ),
                              ],
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}

class UrgentOrderCard extends StatelessWidget {
  final OrderModelbeta orderModel;
  final VoidCallback onAccept;
  final VoidCallback? onRefuse;
  final double? currentLatitude;
  final double? currentLongitude;
  final double Function(double, double, double, double)? calculateDistanceKm;

  const UrgentOrderCard({
    super.key,
    required this.orderModel,
    required this.onAccept,
    this.onRefuse,
    this.currentLatitude,
    this.currentLongitude,
    this.calculateDistanceKm,
  });

  SubServiceModel? get _primarySubService {
    if (orderModel.subServices == null || orderModel.subServices!.isEmpty) {
      return null;
    }
    return orderModel.subServices!.first;
  }

  bool get _hasLocationData {
    final subService = _primarySubService;
    return subService != null && 
           (subService.pickupLatitude != null || subService.dropoffLatitude != null);
  }

  String _getDistanceText() {
    final subService = _primarySubService;
    if (subService == null || 
        currentLatitude == null || 
        currentLongitude == null ||
        calculateDistanceKm == null) {
      return "Location unavailable";
    }

    double? pickupLat = subService.pickupLatitude;
    double? pickupLon = subService.pickupLongitude;
    
    if (pickupLat == null || pickupLon == null) {
      return "Location unavailable";
    }

    final distance = calculateDistanceKm!(
      currentLatitude!,
      currentLongitude!,
      pickupLat,
      pickupLon,
    );

    if (distance < 1) {
      final meters = (distance * 1000).round();
      return "$meters m away";
    }
    return "${distance.toStringAsFixed(1)} km away";
  }

  void _showMapDialog(BuildContext context) {
    final subService = _primarySubService;
    if (subService == null) {
      toastWidget(message: "No location data available", isError: true);
      return;
    }

    final pickupLat = subService.pickupLatitude;
    final pickupLon = subService.pickupLongitude;
    final dropoffLat = subService.dropoffLatitude;
    final dropoffLon = subService.dropoffLongitude;

    if (pickupLat == null && pickupLon == null) {
      toastWidget(message: "No location data available", isError: true);
      return;
    }

    showDialog(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.6,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    subService.isAirportPickup ? "Airport Pickup" : 
                    subService.isRideService ? "Ride Service" : "Location",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (subService.pickupAddress != null) ...[
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Pickup: ${subService.pickupAddress}",
                        style: const TextStyle(fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              if (subService.dropoffAddress != null) ...[
                Row(
                  children: [
                    const Icon(Icons.location_on, color: Colors.red, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Dropoff: ${subService.dropoffAddress}",
                        style: const TextStyle(fontSize: 14),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(
                        pickupLat ?? dropoffLat ?? 0,
                        pickupLon ?? dropoffLon ?? 0,
                      ),
                      minZoom: 10,
                      initialZoom: 13,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                        subdomains: const ['a', 'b', 'c'],
                      ),
                      MarkerLayer(
                        markers: [
                          if (pickupLat != null && pickupLon != null)
                            Marker(
                              width: 50,
                              height: 50,
                              point: LatLng(pickupLat, pickupLon),
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.green,
                                size: 40,
                              ),
                            ),
                          if (dropoffLat != null && dropoffLon != null)
                            Marker(
                              width: 50,
                              height: 50,
                              point: LatLng(dropoffLat, dropoffLon),
                              child: const Icon(
                                Icons.location_pin,
                                color: Colors.red,
                                size: 40,
                              ),
                            ),
                        ],
                      ),
                      if (pickupLat != null && pickupLon != null && 
                          dropoffLat != null && dropoffLon != null)
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: [
                                LatLng(pickupLat, pickupLon),
                                LatLng(dropoffLat, dropoffLon),
                              ],
                              color: Colors.blue,
                              strokeWidth: 4,
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(
            color: Colors.red.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(constants.responsivePadding20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "URGENT",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    "${orderModel.price ?? "0"} \$",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  ClipOval(
                    child: Image.network(
                      (orderModel.customerProfilePicture?.isNotEmpty ?? false)
                          ? orderModel.customerProfilePicture!
                          : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(orderModel.Client ?? 'User')}&background=random&color=fff&size=128',
                      width: 40,
                      height: 40,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          orderModel.Client ?? "",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: ColorConstants().primaryColor,
                          ),
                        ),
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              "Start: ${orderModel.startDate?.substring(0, 10) ?? ""}",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            if (orderModel.orderTime != null && orderModel.orderTime!.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ColorConstants().primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  orderModel.orderTime!,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_hasLocationData) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: ColorConstants().primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: ColorConstants().primaryColor.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.directions_car,
                        color: ColorConstants().primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getDistanceText(),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ColorConstants().primaryColor,
                          ),
                        ),
                      ),
                      InkWell(
                        onTap: () => _showMapDialog(context),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: ColorConstants().primaryColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.map,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                "View on Map",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (_primarySubService?.hasFlightInfo == true) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Colors.blue.withOpacity(0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.flight,
                            color: Colors.blue,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "Flight Information",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${_primarySubService?.flightAirline ?? ''} ${_primarySubService?.flightNumber ?? ''}",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  "Status: ${_primarySubService?.flightStatus ?? 'N/A'}",
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              "${_primarySubService?.flightDepartureIata ?? ''} → ${_primarySubService?.flightArrivalIata ?? ''}",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],
              if (orderModel.subServices != null && orderModel.subServices!.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: orderModel.subServices!.map((subService) {
                    return Container(
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        subService.title ?? "",
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black87,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (onRefuse != null)
                    OutlinedButton(
                      onPressed: onRefuse,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        "Refuse",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox(),
                  Row(
                    children: [
                      Text(
                        "${orderModel.subServices?.length ?? 0} services",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: ColorConstants().secondaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: onAccept,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorConstants().primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          "Accept",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
