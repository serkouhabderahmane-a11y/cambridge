import 'package:flutter/material.dart';
import 'package:dio/dio.dart';

import '../../core/color_constants.dart';
import '../../data/models/flight_model.dart';
import '../../data/models/order_history_model.dart';

class FlightInfoWidget extends StatefulWidget {
  final SubServiceModel? subService;
  final Function(FlightModel) onFlightRetrieved;
  final bool isReadOnly;

  const FlightInfoWidget({
    super.key,
    this.subService,
    required this.onFlightRetrieved,
    this.isReadOnly = false,
  });

  @override
  State<FlightInfoWidget> createState() => _FlightInfoWidgetState();
}

class _FlightInfoWidgetState extends State<FlightInfoWidget> {
  final TextEditingController _flightNumberController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;
  FlightModel? _flightData;

  @override
  void initState() {
    super.initState();
    if (widget.subService?.flightNumber != null) {
      _flightNumberController.text = widget.subService!.flightNumber!;
      _loadExistingFlight();
    }
  }

  void _loadExistingFlight() {
    if (widget.subService?.flightNumber != null) {
      setState(() {
        _flightData = FlightModel(
          flightNumber: widget.subService?.flightNumber,
          airline: widget.subService?.flightAirline,
          departureAirport: widget.subService?.flightDepartureAirport,
          departureIata: widget.subService?.flightDepartureIata,
          arrivalAirport: widget.subService?.flightArrivalAirport,
          arrivalIata: widget.subService?.flightArrivalIata,
          flightStatus: widget.subService?.flightStatus,
          departureTime: widget.subService?.flightDepartureTime,
          arrivalTime: widget.subService?.flightArrivalTime,
          departureTerminal: widget.subService?.flightTerminal,
          departureGate: widget.subService?.flightGate,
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
    if (flightNumber.isEmpty) {
      setState(() {
        _errorMessage = "Please enter a flight number";
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dio = Dio();
      const String baseUrl = "https://api.aviationstack.com/v1";
      const String accessKey = "c8c55c796acda283621bc95c536416b9";
      
      final response = await dio.get(
        "$baseUrl/flights",
        queryParameters: {
          "access_key": accessKey,
          "flight_iata": flightNumber.toUpperCase(),
        },
      );

      if (response.statusCode == 200) {
        final data = response.data;
        
        if (data != null && data["data"] != null && (data["data"] as List).isNotEmpty) {
          final flight = FlightModel.fromJson(data["data"].first);
          setState(() {
            _flightData = flight;
            _isLoading = false;
          });
          widget.onFlightRetrieved(flight);
        } else {
          setState(() {
            _errorMessage = "Flight not found. Please check the flight number.";
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = "Unable to retrieve flight information. Please try again later.";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Unable to retrieve flight information. Please try again later.";
        _isLoading = false;
      });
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
    final bool isAirportService = widget.subService?.isAirportPickup ?? false;

    if (!isAirportService && _flightData == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorConstants().primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: ColorConstants().primaryColor.withOpacity(0.2),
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
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                "Flight Information",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: ColorConstants().primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (!widget.isReadOnly || _flightData == null) ...[
            TextField(
              controller: _flightNumberController,
              enabled: !widget.isReadOnly,
              decoration: InputDecoration(
                labelText: "Flight Number",
                hintText: "e.g., EK202, AF123, VN416",
                prefixIcon: Icon(Icons.confirmation_number, color: ColorConstants().primaryColor),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              textCapitalization: TextCapitalization.characters,
            ),
            const SizedBox(height: 12),

            if (_errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(
                    color: Colors.red.shade700,
                    fontSize: 13,
                  ),
                ),
              ),

            if (!widget.isReadOnly)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _checkFlight,
                  icon: _isLoading
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Icon(Icons.search),
                  label: Text(_isLoading ? "Checking..." : "Check Flight Details"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorConstants().primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
          ],

          if (_flightData != null && _flightData!.hasData) ...[
            const Divider(height: 24),
            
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
            _buildFlightDetailRow("Scheduled Departure", _formatDateTime(_flightData!.departureTime)),
            _buildFlightDetailRow("Scheduled Arrival", _formatDateTime(_flightData!.arrivalTime)),
            _buildFlightDetailRow("Terminal", _flightData!.departureTerminal ?? "N/A"),
            _buildFlightDetailRow("Gate", _flightData!.departureGate ?? "N/A"),

            if (widget.isReadOnly)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isLoading ? null : _refreshFlight,
                    icon: _isLoading
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: ColorConstants().primaryColor,
                            ),
                          )
                        : Icon(Icons.refresh),
                    label: Text(_isLoading ? "Refreshing..." : "Refresh Flight Status"),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: ColorConstants().primaryColor,
                      side: BorderSide(color: ColorConstants().primaryColor),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildFlightDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
