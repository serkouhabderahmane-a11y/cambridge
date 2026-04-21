import 'dart:async';

import 'package:canbridge_seller_clean/main.dart';
import 'package:canbridge_seller_clean/src/presentation/screens/confirm_order/confirm_order.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer';
import 'package:table_calendar/table_calendar.dart';

class CalendarWithEvents extends StatefulWidget {
  final Function(DateTime time) onGetMilestones;

  const CalendarWithEvents({
    super.key,
    required this.onGetMilestones,
  });

  @override
  State<CalendarWithEvents> createState() => _CalendarWithEventsState();
}

class _CalendarWithEventsState extends State<CalendarWithEvents> {
  late Timer _timer;
  bool isLoading = true;
  List<Milestone> events = [];
  Map<DateTime, List<Milestone>> eventsMap = {};

  @override
  void initState() {
    super.initState();
    fetchEvents();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => fetchEvents());
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // 🟢 Fetch data from API
  Future<void> fetchEvents() async {
    events.clear();
    eventsMap.clear();

    const String url = "/provider/calendar";
    List<dynamic>? response = await get(url: url, haveToken: true);

    if (response != null) {
      events = response.map((data) => Milestone.fromJson(data)).toList();
      populateEvents(events);
    }

    setState(() => isLoading = false);
  }

  // 🌍 HTTP GET Request
  Future<List<dynamic>?> get({
    required String url,
    required bool haveToken,
  }) async {
    const String baseUrl = "https://canbridge.devarch-digital.com/api";
    var completeUrl = Uri.parse("$baseUrl$url");
    var headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (haveToken) {
      headers['Authorization'] =
          'Bearer ${constants.token}'; // ← Make sure `constants.token` exists
    }

    try {
      var response = await http.get(completeUrl, headers: headers);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return json.decode(response.body);
      } else {
        log("❌ API Error: ${response.body}");
        return null;
      }
    } catch (error) {
      log("⚠️ Network Error: $error");
      return null;
    }
  }

  // 🗓️ Normalize Date
  DateTime normalizeDate(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  // 🧩 Group events by date
  void populateEvents(List<Milestone> milestones) {
    for (var milestone in milestones) {
      DateTime key = normalizeDate(milestone.startDate);

      if (eventsMap.containsKey(key)) {
        eventsMap[key]!.add(milestone);
      } else {
        eventsMap[key] = [milestone];
      }
    }
  }

  // 🪄 Format date nicely
  String _formatDate(DateTime date) => "${date.day}/${date.month}/${date.year}";

  String _formatDateTime(DateTime dateTime) =>
      "${dateTime.day}/${dateTime.month}/${dateTime.year} à ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";

  // 🗂️ Show events in dialog
  void _showEventsForDay(DateTime selectedDate) {
    DateTime key = normalizeDate(selectedDate);

    if (eventsMap.containsKey(key)) {
      List<Milestone> dayEvents = eventsMap[key]!;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Événements du ${_formatDate(selectedDate)}"),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: dayEvents.map((event) {
                return ListTile(
                  title: Text(event.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600, color: Colors.black87)),
                  subtitle: Text(
                    _formatDateTime(event.startDate),
                    style: const TextStyle(color: Colors.grey),
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fermer"),
            ),
          ],
        ),
      );
    } else {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Aucun événement le ${_formatDate(selectedDate)}"),
          content: const Text("Aucun événement planifié pour ce jour."),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Fermer"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, 6),
            blurRadius: 10,
            color: Colors.grey.withOpacity(0.3),
          ),
        ],
      ),
      child: TableCalendar(
        firstDay: DateTime(2020),
        lastDay: DateTime(2030),
        focusedDay: DateTime.now(),
        headerStyle: const HeaderStyle(
          formatButtonVisible: false,
          titleCentered: true,
          titleTextStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
          leftChevronIcon: Icon(Icons.chevron_left, color: Colors.black),
          rightChevronIcon: Icon(Icons.chevron_right, color: Colors.black),
        ),
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          todayDecoration: BoxDecoration(
            color: Colors.blue.withOpacity(0.4),
            shape: BoxShape.circle,
          ),
          selectedDecoration: const BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
          weekendTextStyle: const TextStyle(
            color: Colors.red,
            fontWeight: FontWeight.bold,
          ),
        ),
        eventLoader: (date) {
          DateTime key = normalizeDate(date);
          return eventsMap[key] ?? [];
        },
        calendarBuilders: CalendarBuilders(
          markerBuilder: (context, date, events) {
            DateTime key = normalizeDate(date);
            if (eventsMap.containsKey(key)) {
              return Positioned(
                bottom: 4,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    eventsMap[key]!.length,
                    (index) => Padding(
                      padding: EdgeInsets.only(left: index * 4.0),
                      child:
                          const Icon(Icons.circle, size: 5, color: Colors.blue),
                    ),
                  ),
                ),
              );
            }
            return null;
          },
        ),
        onDaySelected: (selectedDay, focusedDay) {
          widget.onGetMilestones(selectedDay);
          _showEventsForDay(selectedDay);
        },
      ),
    );
  }
}
