import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'dart:convert';

import 'package:canbridge_seller_clean/main.dart' show constants;
import '../../core/color_constants.dart';
import '../../data/models/flight_model.dart';
import '../screens/newscreens.dart/neworder.dart';

class FlightLookupWidget extends StatefulWidget {
  final ServiceModel service;
  final String orderId;
  final VoidCallback onFlightUpdated;

  const FlightLookupWidget({
    super.key,
    required this.service,
    required this.orderId,
    required this.onFlightUpdated,
  });

  @override
  State<FlightLookupWidget> createState() => _FlightLookupWidgetState();
}

class _FlightLookupWidgetState extends State<FlightLookupWidget> {
  final TextEditingController _flightNumberController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  FlightModel? _flightData;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    if (widget.service.flightNumber != null) {
      _flightNumberController.text = widget.service.flightNumber!;
      _loadExistingFlight();
    }
  }

  void _loadExistingFlight() {
    if (widget.service.flightNumber != null) {
      setState(() {
        _flightData = FlightModel(
          flightNumber: widget.service.flightNumber,
          airline: widget.service.flightAirline,
          departureAirport: widget.service.flightDepartureAirport,
          departureIata: widget.service.flightDepartureIata,
          arrivalAirport: widget.service.flightArrivalAirport,
          arrivalIata: widget.service.flightArrivalIata,
          flightStatus: widget.service.flightStatus,
          departureTime: widget.service.flightDepartureTime,
          arrivalTime: widget.service.flightArrivalTime,
          departureTerminal: widget.service.flightTerminal,
          departureGate: widget.service.flightGate,
        );
      });
    }
  }

  @override
  void dispose() {
    _flightNumberController.dispose();
    super.dispose();
  }

Future<void> _checkFlight() async {
  final flightNumber = _flightNumberController.text.trim();

  print("\n==============================");
  print("🚀 START FLIGHT SEARCH");
  print("==============================");

  print("📥 Raw input flight number: '$flightNumber'");

  if (flightNumber.isEmpty) {
    print("❌ Flight number is empty");
    setState(() {
      _errorMessage = "Please enter a flight number";
    });
    return;
  }

  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  const accessKey = "c8c55c796acda283621bc95c536416b9";
  const baseUrl = "https://api.aviationstack.com/v1/flights";

  final dio = Dio();

  final params = {
    "access_key": accessKey,
    "flight_iata": flightNumber.toUpperCase(),
  };

  print("\n🌐 REQUEST DETAILS");
  print("URL: $baseUrl");
  print("Query Parameters:");
  print(params);

  try {
    final response = await dio.get(
      baseUrl,
      queryParameters: params,
    );

    print("\n==============================");
    print("📡 SERVER RESPONSE RECEIVED");
    print("==============================");

    print("Status Code: ${response.statusCode}");

    print("\n📜 Response Headers:");
    response.headers.forEach((k, v) {
      print("$k : $v");
    });

    print("\n📦 Raw Response Body:");
    print(response.data);

    print("\n🧾 Pretty JSON Response:");
    print(const JsonEncoder.withIndent('  ').convert(response.data));

    if (response.data == null) {
      print("❌ Response data is null");
    }

    if (response.data["data"] == null) {
      print("❌ 'data' field is missing from response");
    }

    if (response.data["data"] is List) {
      print("📊 Number of flights returned: ${(response.data["data"] as List).length}");
    }

    if (response.data["data"] != null &&
        (response.data["data"] as List).isNotEmpty) {
      print("\n✅ Flight FOUND!");

      final flightJson = response.data["data"].first;

      print("\n✈️ First flight raw JSON:");
      print(const JsonEncoder.withIndent('  ').convert(flightJson));

      final flight = FlightModel.fromJson(flightJson);

      print("\n🧩 Parsed FlightModel:");
      print("Airline: ${flight.airline}");
      print("Flight Number: ${flight.flightNumber}");
      print("Departure Airport: ${flight.departureAirport}");
      print("Arrival Airport: ${flight.arrivalAirport}");

      setState(() {
        _flightData = flight;
        _isLoading = false;
        _isEditing = false;
      });

      print("\n💾 Saving flight to order...");
      await _saveFlightToOrder(flight);
      print("✅ Flight saved successfully");
    } else {
      print("\n⚠️ No flights found in API response");

      setState(() {
        _errorMessage = "Flight not found. Please check the flight number.";
        _isLoading = false;
      });
    }
  } on DioException catch (e) {
    print("\n==============================");
    print("🔥 DIO ERROR");
    print("==============================");

    print("Error message: ${e.message}");
    print("Error type: ${e.type}");

    if (e.requestOptions != null) {
      print("\n📤 Request that caused error:");
      print("URL: ${e.requestOptions.uri}");
      print("Method: ${e.requestOptions.method}");
      print("Headers: ${e.requestOptions.headers}");
    }

    if (e.response != null) {
      print("\n📡 Server error response:");
      print("Status code: ${e.response?.statusCode}");
      print("Body: ${e.response?.data}");
    } else {
      print("\n❌ No response received from server");
    }

    setState(() {
      _errorMessage = "Unable to retrieve flight information.";
      _isLoading = false;
    });
  } catch (e) {
    print("\n==============================");
    print("💥 UNKNOWN ERROR");
    print("==============================");

    print(e.toString());

    setState(() {
      _errorMessage = "Unexpected error occurred.";
      _isLoading = false;
    });
  }

  print("\n==============================");
  print("🏁 END FLIGHT SEARCH");
  print("==============================\n");
}

  Future<void> _saveFlightToOrder(FlightModel flight) async {
    try {
      final dio = Dio();
      final String url = 
          'https://canbridge.devarch-digital.com/api/provider/order/${widget.orderId}/flight';
      
      await dio.post(
        url,
        data: {
          'service_id': widget.service.id,
          'flight_number': flight.flightNumber,
          'airline': flight.airline,
          'departure_airport': flight.departureAirport,
          'departure_iata': flight.departureIata,
          'arrival_airport': flight.arrivalAirport,
          'arrival_iata': flight.arrivalIata,
          'flight_status': flight.flightStatus,
          'departure_time': flight.departureTime,
          'arrival_time': flight.arrivalTime,
          'terminal': flight.departureTerminal,
          'gate': flight.departureGate,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer ${constants.token}',
            'Accept': 'application/json',
          },
        ),
      );
      
      widget.onFlightUpdated();
    } catch (e) {
      print("Error saving flight: $e");
    }
  }

  Future<void> _refreshFlight() async {
    await _checkFlight();
  }

  String _formatDateTime(String? dateTimeStr) {
    if (dateTimeStr == null || dateTimeStr.isEmpty) return "N/A";
    try {
      final dateTime = DateTime.parse(dateTimeStr);
      return "${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";
    } catch (e) {
      return dateTimeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isAirportService = widget.service.isAirportService;

    if (!isAirportService && _flightData == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ColorConstants().primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConstants().primaryColor.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.flight,
                color: ColorConstants().primaryColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                "Flight Information",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants().primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (_isEditing || _flightData == null) ...[
            TextField(
              controller: _flightNumberController,
              decoration: InputDecoration(
                labelText: "Flight Number",
                hintText: "e.g., EK202, AF123, VN416",
                prefixIcon: Icon(Icons.confirmation_number, 
                    color: ColorConstants().primaryColor, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 8),

            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 12,
                  ),
                ),
              ),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : _checkFlight,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.search, size: 18),
                    label: Text(_isLoading ? "Checking..." : "Check Flight"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstants().primaryColor,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                if (_flightData != null) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isEditing = false;
                      });
                    },
                    child: const Text("Cancel"),
                  ),
                ],
              ],
            ),
          ],

          if (_flightData != null && _flightData!.hasData && !_isEditing) ...[
            _buildFlightDetailRow("Airline", _flightData!.airline ?? "N/A"),
            _buildFlightDetailRow("Flight", _flightData!.flightNumber ?? "N/A"),
            _buildFlightDetailRow(
              "Departure", 
              "${_flightData!.departureAirport ?? 'N/A'} (${_flightData!.departureIata ?? 'N/A'})"
            ),
            _buildFlightDetailRow(
              "Arrival", 
              "${_flightData!.arrivalAirport ?? 'N/A'} (${_flightData!.arrivalIata ?? 'N/A'})"
            ),
            _buildFlightDetailRow("Status", _flightData!.flightStatus ?? "N/A"),
            _buildFlightDetailRow("Departure", _formatDateTime(_flightData!.departureTime)),
            _buildFlightDetailRow("Arrival", _formatDateTime(_flightData!.arrivalTime)),
            _buildFlightDetailRow("Terminal", _flightData!.departureTerminal ?? "N/A"),
            _buildFlightDetailRow("Gate", _flightData!.departureGate ?? "N/A"),
            
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _refreshFlight,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.refresh, size: 18),
                    label: Text(_isLoading ? "Refreshing..." : "Refresh Status"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ColorConstants().primaryColor,
                      side: BorderSide(color: ColorConstants().primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isEditing = true;
                    });
                  },
                  child: const Text("Change"),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFlightDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
