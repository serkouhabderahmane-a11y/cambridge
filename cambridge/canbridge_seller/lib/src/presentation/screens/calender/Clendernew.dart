import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/core/color_constants.dart';
import 'package:canbridge_seller_clean/src/core/constants.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/calender/availbility.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/calender/breaksoff.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/newscreens.dart/neworder.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class CalendarPage extends StatefulWidget {
  const CalendarPage({Key? key}) : super(key: key);

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selectedDate = DateTime.now();
  List<OrderModel> orders = [];
  List<ServiceModel> displayedServices = [];
  bool isLoading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    fetchOrders();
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

      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final List data = body['data'] ?? [];

        print("✅ Orders fetched: ${data.length}");

        List<OrderModel> loadedOrders =
            data.map((e) => OrderModel.fromJson(e)).toList();

        // Debug print — show services only
        for (var order in loadedOrders) {
          print("🧾 Order ID: ${order.id}");
          if (order.services.isEmpty) {
            print("   ⚠ No services found for this order");
          } else {
            for (var service in order.services) {
              print(
                  "   🔹 Service: ${service.title} | Start: ${service.startDate} | Time: ${service.startTime}");
            }
          }
        }

        // ✅ Only extract services (ignore subservices)
        List<ServiceModel> allServices = loadedOrders
            .expand((order) => order.services)
            .where((s) => s.startDate != null)
            .toList();

        setState(() {
          orders = loadedOrders;
          displayedServices = allServices;
          isLoading = false;
          error = null;
        });
      } else {
        throw Exception('Failed to load orders');
      }
    } catch (e) {
      print('❌ Error fetching orders: $e');
      setState(() {
        error = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          "Calendar",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),

      // Floating Action Buttons
      floatingActionButton: SpeedDial(
        icon: Icons.add,
        activeIcon: Icons.close,
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        overlayColor: Colors.black,
        overlayOpacity: 0.4,
        spacing: 12,
        spaceBetweenChildren: 12,
        children: [
          SpeedDialChild(
            child: const Icon(Icons.event_busy, color: Colors.blue),
            backgroundColor: const Color(0xFFD6E9FF),
            label: 'Breaks-Days off',
            labelBackgroundColor: Colors.black87,
            labelStyle: const TextStyle(color: Colors.white),
            onTap: () => Navigator.pushNamed(context, '/breaksDaysOff'),
          ),
          SpeedDialChild(
            child: const Icon(Icons.access_time, color: Colors.blue),
            backgroundColor: const Color(0xFFD6E9FF),
            label: 'Availability',
            labelBackgroundColor: Colors.black87,
            labelStyle: const TextStyle(color: Colors.white),
            onTap: () => Navigator.pushNamed(context, '/availability'),
          ),
        ],
      ),

      body: Column(
        children: [
          CustomCalendarPage(onDateSelected: filterByDate),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(child: Text(error!))
                    : displayedServices.isEmpty
                        ? const Center(
                            child: Text("No subservices found."),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: displayedServices.length,
                            itemBuilder: (context, index) {
                              final s = displayedServices[index];
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _buildServiceCard(s),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  void filterByDate(DateTime selectedDate) {
    setState(() {
      displayedServices = orders
          .expand((order) => order.services)
          .where((s) =>
              s.startDate != null &&
              DateUtils.isSameDay(s.startDate!.date, selectedDate))
          .toList();
    });

    print(
        "📅 Filtered ${displayedServices.length} services for ${selectedDate.toIso8601String()}");
  }

  /// Widget for displaying each subservice card
  Widget _buildServiceCard(ServiceModel s) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 5, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.room_service, color: Colors.blue),
                  const SizedBox(width: 8),
                  Text(
                    s.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                ],
              ),
              Text(
                s.startTime ?? '',
                style:
                    const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            getDisplayName(s.categoryName),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.location_on, size: 22, color: Colors.grey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  s.pickup?.address ?? 'No address',
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1C2A45),
                      fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.price_change, size: 20, color: Colors.grey),
              const SizedBox(width: 8),
              Text(
                "${s.price} \$",
                style:
                    const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (s.startDate != null)
            Text(
              "Date: ${DateFormat('dd/MM/yyyy').format(s.startDate!.date!)}",
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
        ],
      ),
    );
  }
}

// --------------------- CALENDAR WIDGET ---------------------
class CustomCalendarPage extends StatefulWidget {
  final Function(DateTime) onDateSelected;

  const CustomCalendarPage({Key? key, required this.onDateSelected})
      : super(key: key);

  @override
  _CustomCalendarPageState createState() => _CustomCalendarPageState();
}

class _CustomCalendarPageState extends State<CustomCalendarPage> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3))
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime.utc(2020, 1, 1),
        lastDay: DateTime.utc(2030, 12, 31),
        focusedDay: _focusedDay,
        selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
        calendarFormat: CalendarFormat.twoWeeks,
        startingDayOfWeek: StartingDayOfWeek.monday,
        onDaySelected: (selectedDay, focusedDay) {
          setState(() {
            _selectedDay = selectedDay;
            _focusedDay = focusedDay;
          });
          widget.onDateSelected(selectedDay);
        },
        onPageChanged: (focusedDay) => _focusedDay = focusedDay,
        calendarStyle: const CalendarStyle(
          todayDecoration: BoxDecoration(
            color: Colors.blueAccent,
            shape: BoxShape.circle,
          ),
          selectedDecoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
          defaultTextStyle: TextStyle(color: Colors.black),
          weekendTextStyle: TextStyle(color: Colors.black),
          outsideTextStyle: TextStyle(color: Colors.grey),
        ),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          leftChevronIcon: Icon(Icons.chevron_left),
          rightChevronIcon: Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
