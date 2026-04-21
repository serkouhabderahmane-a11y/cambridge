class FlightModel {
  final String? flightNumber;
  final String? airline;
  final String? airlineIata;
  final String? departureAirport;
  final String? departureIata;
  final String? departureTime;
  final String? departureTerminal;
  final String? departureGate;
  final String? arrivalAirport;
  final String? arrivalIata;
  final String? arrivalTime;
  final String? arrivalTerminal;
  final String? arrivalGate;
  final String? flightStatus;

  FlightModel({
    this.flightNumber,
    this.airline,
    this.airlineIata,
    this.departureAirport,
    this.departureIata,
    this.departureTime,
    this.departureTerminal,
    this.departureGate,
    this.arrivalAirport,
    this.arrivalIata,
    this.arrivalTime,
    this.arrivalTerminal,
    this.arrivalGate,
    this.flightStatus,
  });

  factory FlightModel.fromJson(Map<String, dynamic> json) {
    final flight = json['flight'] ?? {};
    final airline = json['airline'] ?? {};
    final departure = json['departure'] ?? {};
    final arrival = json['arrival'] ?? {};

    return FlightModel(
      flightNumber: flight['iata'] ?? flight['number'],
      airline: airline['name'],
      airlineIata: airline['iata'],
      departureAirport: departure['airport'],
      departureIata: departure['iata'],
      departureTime: departure['scheduled'],
      departureTerminal: departure['terminal'],
      departureGate: departure['gate'],
      arrivalAirport: arrival['airport'],
      arrivalIata: arrival['iata'],
      arrivalTime: arrival['scheduled'],
      arrivalTerminal: arrival['terminal'],
      arrivalGate: arrival['gate'],
      flightStatus: json['flight_status'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'flight_number': flightNumber,
      'airline': airline,
      'airline_iata': airlineIata,
      'departure_airport': departureAirport,
      'departure_iata': departureIata,
      'departure_time': departureTime,
      'departure_terminal': departureTerminal,
      'departure_gate': departureGate,
      'arrival_airport': arrivalAirport,
      'arrival_iata': arrivalIata,
      'arrival_time': arrivalTime,
      'arrival_terminal': arrivalTerminal,
      'arrival_gate': arrivalGate,
      'flight_status': flightStatus,
    };
  }

  static FlightModel? fromOrderJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return FlightModel(
      flightNumber: json['flight_number'],
      airline: json['airline'],
      airlineIata: json['airline_iata'],
      departureAirport: json['departure_airport'],
      departureIata: json['departure_iata'],
      departureTime: json['departure_time'],
      departureTerminal: json['departure_terminal'],
      departureGate: json['departure_gate'],
      arrivalAirport: json['arrival_airport'],
      arrivalIata: json['arrival_iata'],
      arrivalTime: json['arrival_time'],
      arrivalTerminal: json['arrival_terminal'],
      arrivalGate: json['arrival_gate'],
      flightStatus: json['flight_status'],
    );
  }

  bool get hasData => flightNumber != null || airline != null;
}
