import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../data/models/flight_model.dart';
import '../../data/repository/api_repository.dart';

abstract class FlightServices {
  Future<FlightModel?> getFlightDetails(String flightNumber);
}

class FlightServicesImpl implements FlightServices {
  final ApiRepository apiRepository;
  static const String _aviationstackBaseUrl = "https://api.aviationstack.com/v1";
  static const String _accessKey = "c8c55c796acda283621bc95c536416b9";

  FlightServicesImpl({required this.apiRepository});

  @override
  Future<FlightModel?> getFlightDetails(String flightNumber) async {
    try {
      final url = Uri.parse(
        "$_aviationstackBaseUrl/flights?access_key=$_accessKey&flight_iata=${flightNumber.toUpperCase()}"
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        
        if (data != null && data["data"] != null) {
          final List<dynamic> flights = data["data"];
          if (flights.isNotEmpty) {
            return FlightModel.fromJson(flights.first);
          }
        }
      }
      
      return null;
    } catch (e) {
      print("Error fetching flight details: $e");
      return null;
    }
  }
}
