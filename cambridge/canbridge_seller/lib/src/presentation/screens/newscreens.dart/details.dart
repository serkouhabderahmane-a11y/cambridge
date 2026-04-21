import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:canbridge_seller_clean/src/data/models/gig_model.dart';
import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/data/models/flight_model.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/chat/chat.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/confirm_order/confirm_order.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/bookcardnew.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/tracking.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/flight_lookup_widget.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:dio/dio.dart';

class OrderDetailsPage extends StatefulWidget {
  final String id;

  const OrderDetailsPage({super.key, required this.id});

  @override
  State<OrderDetailsPage> createState() => _OrderDetails2PageState();
}

class _OrderDetails2PageState extends State<OrderDetailsPage> {
  OrderDetails2? order;
  bool _isExpanded = true;
  bool _isLoading = true; // 1. Add this

  @override
  void initState() {
    super.initState();
    fetchOrderDetails2();
  }

  Future<void> fetchOrderDetails2() async {
    final String token = constants.token;
    final String url =
        'https://canbridge.devarch-digital.com/api/provider/order/${widget.id}';

    try {
      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      );
      print('========================================');
      print('ORDER DETAILS API RESPONSE:');
      print(response.body);
      print('========================================');
      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final fetchedOrder = OrderDetails2.fromJson(jsonData);

        print('[DETAILS DEBUG] Parsed order - id: ${fetchedOrder.id}, conversationId: ${fetchedOrder.conversationId}');

        setState(() {
          order = fetchedOrder;
          _isLoading = false;
        });
      } else {
        print('❌ Error: ${response.statusCode} - ${response.body}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('⚠️ Exception: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Order details",
          style: TextStyle(color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading // 3. Show loader or content
          ? BeautifulLoader()
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildProfileCard(),
                  const SizedBox(height: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: order!.services.map((service) {
                      return _buildServiceWidget(service);
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              ClipOval(
                child: Image.network(
                  (order?.customer.profilePicture?.isNotEmpty ?? false)
                      ? order!.customer.profilePicture!
                      : 'https://ui-avatars.com/api/?name=${Uri.encodeComponent(order?.customer.fullName ?? 'User')}&background=random&color=fff&size=128',
                  width: 50,
                  height: 50,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      order?.customer.fullName ?? "",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    RatingStars(
                      rating: 5,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 12,
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatScreen(
                    provider: order!.customer,
                    clientId: order!.customer.id,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(36),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
            ),
            child: const Text("Contact"),
          ),
          _buildApproveAllBar(),
          const SizedBox(
            height: 12,
          ),
        ],
      ),
    );
  }

  Widget _buildServiceWidget(
    ServiceModel service,
  ) {
    return CollapsibleServiceWidget(
      service: service,
      orderId: widget.id.toString(),
      fetchOrderDetails: fetchOrderDetails2,
    ); /*Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),re
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Image.asset(
                  getIconForService(service.categoryName),
                  width: 28,
                  height: 28,
                  color: ColorConstants().primaryColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    border: Border.all(color: ColorConstants().primaryColor),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    formatStatus(service.status),
                    style: TextStyle(color: ColorConstants().primaryColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service-specific content
            _buildServiceDetails(service),

            // Shared widget
            AddOnsConfirmationWidget(
              addOns: service.description,
              onViewMore: () => print('View more for ${service.title}'),
              onConfirm: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => OrderTrackingPage(
                            id: int.tryParse(widget.id.toString()) ?? -1,
                            service: service,
                            onAction: () {
                              fetchOrderDetails2();
                            },
                            rebuild: () {
                              fetchOrderDetails2();
                            },
                          )),
                );
              },
            ),
          ],
        ),
      ),
    );*/
  }

  bool get hasDraftService {
    if (order == null) return false;

    for (final service in order!.services) {
      print('🟡 Service status found: ${service.status}');
    }

    return order!.services.any(
      (service) => service.status.toLowerCase() == 'draft',
    );
  }

  Future<void> approveAllServices(OrderDetails2 content) async {
    String baseUrl = "https://canbridge.devarch-digital.com/api";

    final url = Uri.parse('$baseUrl/provider/order/${content.id}/approve/all');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer ${constants.token}',
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ All services approved');
        toastWidget(
            message: "All services approved successfully", isError: false);
      } else {
        final errorMessage =
            json.decode(response.body)['error'] ?? 'Unknown error';
        toastWidget(message: errorMessage, isError: true);
      }
    } catch (e) {
      print('❌ approveAllServices error: $e');
    }
  }

  void showApproveAllDialog(OrderDetails2 content) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: const [
              Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
              SizedBox(width: 10),
              Text("Approve all services"),
            ],
          ),
          content: const Text(
            "You are about to approve all draft services in this order.\n\n"
            "This action cannot be undone.",
            style: TextStyle(fontSize: 15, height: 1.4),
          ),
          actionsPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await approveAllServices(content);
                await fetchOrderDetails2(); // 🔄 refresh page
              },
              child: const Text("Approve all"),
            ),
          ],
        );
      },
    );
  }
Widget _buildApproveAllBar() {
  if (!hasDraftService) return const SizedBox.shrink();

  return SafeArea(
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: ColorConstants().primaryColor,
        minimumSize: const Size.fromHeight(40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
      onPressed: () {
        showApproveAllDialog(order!);
      },
      child: const Text(
        "Approve all",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    ),
  );
}

  Widget _buildServiceDetails(ServiceModel service) {
    final category = service.categoryName.toLowerCase();

    /// 🚗 TRANSPORT SERVICES (Airport / Ride)
    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Date",
              _formatDate(service.startDate!.date),
            ),
          _rowIfValid(Icons.access_time, "Time", service.startTime),
          _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
          _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
          _rowIfValid(
              Icons.people, "Passengers", service.passengersCount?.toString()),
          _rowIfValid(Icons.speed, "Price / km",
              service.pricePerKm != null ? "${service.pricePerKm} C\$" : null),
          _rowIfValid(Icons.attach_money, "Base Price", "${service.price} C\$"),
        ],
      );
    }

    /// 📄 PAPER / VISA / DOCUMENT SERVICES
    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Start Date",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "End Date",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(Icons.location_on, "Location", service.pickup?.address),
          _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
          if (service.serviceOptions != null)
            ...service.serviceOptions!.entries
                .where((entry) => entry.value['selected'] == "1")
                .map((entry) {
              return _rowIfValid(
                Icons.check_circle,
            entry.key
      .replaceAll('_', ' ')
      .replaceAll('sim', 'sin')
      .replaceFirstMapped(
        RegExp(r'^.'),
        (match) => match.group(0)!.toUpperCase(),
      ),
                "${entry.value['price']} C\$",
              );
            }),
        ],
      );
    }

    /// 🏨 ACCOMMODATION SERVICES
    if (category.contains("accommodation")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowIfValid(Icons.people, "Guests", service.guestsCount?.toString()),
          _rowIfValid(
              Icons.nightlight,
              "Price / Night",
              service.servicePricePerNight != null
                  ? "${service.servicePricePerNight} C\$"
                  : null),
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "From",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "To",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(
              Icons.attach_money, "Total Price", "${service.price} C\$"),
        ],
      );
    }

    /// 🧩 FALLBACK — SHOW EVERYTHING AVAILABLE
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.startDate?.date != null)
          _rowIfValid(
            Icons.calendar_today,
            "Date",
            _formatDate(service.startDate!.date),
          ),
        if (service.endDate?.date != null)
          _rowIfValid(
            Icons.event,
            "End Date",
            _formatDate(service.endDate!.date),
          ),
        _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
        _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }

  Widget _rowIfValid(IconData icon, String label, String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, "$label: $value"),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }
Widget _infoRow(
  IconData icon,
  String label, {
  String? trailing,
}) {
  final bool isPrice = icon == Icons.attach_money;

  if (isPrice) {
    // 💰 SUBTLE PRICE ROW (ORIGINAL)
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.06),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(
            Icons.attach_money,
            size: 16,
            color: Colors.green.shade700,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.green.shade900,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
          if (trailing != null)
            Text(
              trailing,
              style: TextStyle(
                color: Colors.green.shade900,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
        ],
      ),
    );
  }

  // ℹ️ NORMAL INFO ROW (ORIGINAL)
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: Colors.grey),
        const SizedBox(width: 6),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: label,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 14,
                  ),
                ),
                if (trailing != null)
                  TextSpan(
                    text: trailing,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}


  Widget _buildAirportPickupCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/airport-vector-icon-Photoroom.png',
                              width: 28,
                              height: 28,
                              color: ColorConstants().primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Title ",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  RatingStars(
                                    rating: 5,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConstants().primaryColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "approuved",
                                      style: TextStyle(
                                          color: ColorConstants().primaryColor),
                                    ),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Expanded section
                        if (_isExpanded)
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoRow(
                                  Icons.directions_car, "Black Opel Corsa"),
                              _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                              _infoRow(Icons.people, "2 Passengers"),
                              _infoRow(Icons.attach_money,
                                  "Price starting from: 200 C\$"),
                            ], // Use the passed widgets here
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          const ArrivalDetailsWidget(
                            dateTime: '14-04-2025 at 08:00 am',
                            airportName: 'Toronto International Airport',
                            destination: 'North York',
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded)
                          AddOnsConfirmationWidget(
                            addOns: 'Water bottles - Snacks',
                            onViewMore: () => print('View more tapped'),
                            onConfirm: () => {
                              /* Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const OrderTrackingPage()),
                              )*/
                            },
                          )
                      ]))),
          Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom:
                      BorderSide(color: ColorConstants().borderColor, width: 1),
                ),
                borderRadius: BorderRadius.circular(0),
              ),
              child: Container(
                  padding: const EdgeInsets.only(left: 16, right: 16),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              getIconForService("ride"),
                              width: 28,
                              height: 28,
                              color: ColorConstants().primaryColor,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "service title",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  RatingStars(
                                    rating: 5,
                                  ),
                                ],
                              ),
                            ),
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  _isExpanded = !_isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                          color: ColorConstants().primaryColor),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "in progress",
                                      style: TextStyle(
                                          color: ColorConstants().primaryColor),
                                    ),
                                  ),
                                  Icon(
                                    _isExpanded
                                        ? Icons.keyboard_arrow_up
                                        : Icons.keyboard_arrow_down,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Expanded section
                        if (_isExpanded)
                          Wrap(
                            spacing: 16,
                            runSpacing: 8,
                            children: [
                              _infoRow(
                                  Icons.directions_car, "Black Opel Corsa"),
                              _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                              _infoRow(Icons.people, "2 Passengers"),
                              _infoRow(Icons.attach_money,
                                  "Price starting from: 200 C\$"),
                            ], // Use the passed widgets here
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          const ArrivalDetailsWidget(
                            dateTime: '14-04-2025 at 08:00 am',
                            airportName: 'Toronto International Airport',
                            destination: 'North York',
                          ),
                        if (_isExpanded) const SizedBox(height: 12),
                        if (_isExpanded)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Divider(
                              color: Colors.grey.shade300,
                              thickness: 1,
                            ),
                          ),
                        if (_isExpanded)
                          AddOnsConfirmationWidget(
                            addOns: 'Water bottles - Snacks',
                            onViewMore: () => print('View more tapped'),
                            onConfirm: () => {
                              /*  Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const OrderTrackingPage()),
                              )*/
                            },
                          )
                      ]))),
          Padding(
            padding: EdgeInsets.only(left: 16, bottom: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: "Total package price: ",
                      style: TextStyle(fontWeight: FontWeight.normal),
                    ),
                    TextSpan(
                      text: "${order?.totalPrice ?? '0'} C\$",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class OrderDetails2 {
  final String id;
  final String title;
  final String description;
  final String status;
  final String totalPrice;
  final Customer customer;
  final List<ServiceModel> services;
  final int? conversationId;

  OrderDetails2({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.totalPrice,
    required this.customer,
    required this.services,
    this.conversationId,
  });

  factory OrderDetails2.fromJson(Map<String, dynamic> json) {
    final services = (json['services'] as List<dynamic>? ?? [])
        .map((x) => ServiceModel.fromJson(x))
        .toList();
    
    String orderTotalPrice = OrderModel.calculateTotalPrice(services);
    
    int? convId;
    if (json['conversation_id'] != null) {
      convId = int.tryParse(json['conversation_id'].toString());
    } else if (json['conversationId'] != null) {
      convId = int.tryParse(json['conversationId'].toString());
    } else if (json['chat_id'] != null) {
      convId = int.tryParse(json['chat_id'].toString());
    }
    
    return OrderDetails2(
      id: json['id']?.toString() ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      totalPrice: orderTotalPrice,
      customer: Customer.fromJson(json['customer'] ?? {}),
      services: services,
      conversationId: convId,
    );
  }
}

class Category {
  final String name;

  Category({required this.name});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(name: json['name']);
  }
}

class BeautifulLoader extends StatefulWidget {
  const BeautifulLoader({super.key});

  @override
  State<BeautifulLoader> createState() => _BeautifulLoaderState();
}

class _BeautifulLoaderState extends State<BeautifulLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _iconController;
  late Animation<double> _rotationAnimation;

  int _dotCount = 0;
  String _loadingText = "Chargement";
  Timer? _dotTimer;

  @override
  void initState() {
    super.initState();

    // Flip animation for the icon
    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();

    _rotationAnimation =
        Tween<double>(begin: 0, end: pi * 2).animate(_iconController);

    // Dot animation logic
    _dotTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      setState(() {
        _dotCount = (_dotCount + 1) % 4;
      });
    });
  }

  @override
  void dispose() {
    _iconController.dispose();
    _dotTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    String dots = "." * _dotCount;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: _rotationAnimation,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationAnimation.value,
                child: Icon(
                  Icons.autorenew,
                  size: 48,
                  color: Colors.blueAccent,
                ),
              );
            },
          ),
          const SizedBox(height: 20),
          Text(
            "$_loadingText$dots",
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black87,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}
class CollapsibleServiceWidget extends StatefulWidget {
  final ServiceModel service;
  final String orderId;
  final VoidCallback fetchOrderDetails;

  const CollapsibleServiceWidget({
    Key? key,
    required this.service,
    required this.orderId,
    required this.fetchOrderDetails,
  }) : super(key: key);

  @override
  State<CollapsibleServiceWidget> createState() =>
      _CollapsibleServiceWidgetState();
}

class _CollapsibleServiceWidgetState extends State<CollapsibleServiceWidget>
    with SingleTickerProviderStateMixin {
  bool _isExpanded = false;

  late final AnimationController _controller;
  late final Animation<double> _arrowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _arrowAnimation = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      _isExpanded ? _controller.forward() : _controller.reverse();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // ───────────────────────── STATUS HELPERS ─────────────────────────

  String _normalizeStatus(String status) =>
      status.trim().toLowerCase();

  String _shortStatus(String status) {
    switch (_normalizeStatus(status)) {
      case 'draft':
        return 'Pending';
      case 'seller_approved':
      case 'provider_approved':
        return 'Approved';
      case 'client_paid':
      case 'booked':
        return 'Booked';
      case 'seller_on_the_way':
        return 'On the way';
      case 'seller_on_spot':
        return 'On site';
      case 'service_completed':
        return 'Finished';
      case 'finished':
      case 'completed':
        return 'Completed';
      default:
        return 'In progress';
    }
  }

  String _statusNote(String status) {
    switch (_normalizeStatus(status)) {
      case 'draft':
        return 'Waiting for provider approval.';
      case 'seller_approved':
      case 'provider_approved':
        return 'Approved by provider. Waiting for client payment.';
      case 'client_paid':
      case 'booked':
        return 'Payment confirmed. Service is booked.';
      case 'seller_on_the_way':
        return 'Provider is on the way to the location.';
      case 'seller_on_spot':
        return 'Provider has arrived at the service location.';
      case 'service_completed':
        return 'Service completed. Waiting for final confirmation.';
      case 'finished':
      case 'completed':
        return 'Order fully completed.';
      default:
        return '';
    }
  }

  Color _statusColor(String status) {
    switch (_normalizeStatus(status)) {
      case 'draft':
        return Colors.orange;
      case 'seller_approved':
        return Colors.blue;
      case 'client_paid':
        return Colors.green;
      case 'finished':
      case 'completed':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }

  Widget _statusChip(String status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        _shortStatus(status),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  // ───────────────────────── BUILD ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// HEADER
            InkWell(
              onTap: _toggleExpanded,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset(
                    getIconForService(service.categoryName),
                    width: 28,
                    height: 28,
                    color: ColorConstants().primaryColor,
                  ),
                  const SizedBox(width: 10),

                  /// TITLE
                  Expanded(
                    child: Text(
                      service.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  _statusChip(service.status),
                  const SizedBox(width: 6),
                  RotationTransition(
                    turns: _arrowAnimation,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                ],
              ),
            ),

            /// STATUS NOTE
            if (_statusNote(service.status).isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _statusNote(service.status),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
              ),

            /// EXPANDABLE CONTENT
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: ConstrainedBox(
                constraints: _isExpanded
                    ? const BoxConstraints()
                    : const BoxConstraints(maxHeight: 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildServiceDetails(service),
                    AddOnsConfirmationWidget(
                      addOns: service.description,
                      onViewMore: () {},
                      onConfirm: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => OrderTrackingPage(
                              id: int.tryParse(widget.orderId) ?? -1,
                              service: service,
                              onAction: widget.fetchOrderDetails,
                              rebuild: widget.fetchOrderDetails,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ───────────────────────── DETAILS (UNCHANGED LOGIC) ─────────────────────────

  Widget _buildServiceDetails(ServiceModel service) {
    final category = service.categoryName.toLowerCase();

    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(Icons.calendar_today, "Date",
                _formatDate(service.startDate!.date)),
          _rowIfValid(Icons.access_time, "Time", service.startTime),
          _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
          _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
          _rowIfValid(Icons.people, "Passengers",
              service.passengersCount?.toString()),
          _rowIfValid(Icons.speed, "Price / km",
              service.pricePerKm != null ? " C\$ ${service.pricePerKm}" : null),
          _rowIfValid(Icons.attach_money, "Base Price", "  C\$ ${service.price}"),
          const SizedBox(height: 12),
          FlightLookupWidget(
            service: service,
            orderId: widget.orderId,
            onFlightUpdated: () {
              widget.fetchOrderDetails();
            },
          ),  
     Padding(
  padding: const EdgeInsets.only(top: 12),
  child: ClipRRect(
    borderRadius: BorderRadius.circular(12),
    child: Image.network(
      Uri.encodeFull(service.travelproof ?? ""),
      height: 180,
      width: double.infinity,
      fit: BoxFit.cover,

      // 👇 Helps servers that block non-browser clients
      headers: const {
        "Accept": "image/webp,image/*,*/*;q=0.8",
      },

      // 👇 Prevents silent WebP failures on Web
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const SizedBox(
          height: 180,
          child: Center(child: CircularProgressIndicator()),
        );
      },

      // 👇 Clean fallback if WebP fails
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 180,
          width: double.infinity,
          color: Colors.grey.shade200,
          alignment: Alignment.center,
          child: const Text(
            "Image unavailable",
            style: TextStyle(color: Colors.black54),
          ),
        );
      },
    ),
  ),
)
        ],
      );
    }

    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(Icons.calendar_today, "Start Date",
                _formatDate(service.startDate!.date)),
          if (service.endDate?.date != null)
            _rowIfValid(Icons.event, "End Date",
                _formatDate(service.endDate!.date)),
          _rowIfValid(Icons.location_on, "Location",
              service.pickup?.address),
          _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }
Widget _rowIfValid(IconData icon, String label, String? value) {
  if (value == null ||
      value.trim().isEmpty ||
      value.toLowerCase() == 'null') {
        print("aaaaaaaaaaaaaa" + value.toString());
    return const SizedBox.shrink();
  }

  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: _infoRow(icon, "$label: $value"),
  );
}

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }
}
