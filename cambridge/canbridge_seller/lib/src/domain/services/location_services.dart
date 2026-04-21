import 'package:geolocator/geolocator.dart';

abstract class LocationServices {
  Future<Position> getCurrentPosition();

  Future<String> getLocationName();
}
