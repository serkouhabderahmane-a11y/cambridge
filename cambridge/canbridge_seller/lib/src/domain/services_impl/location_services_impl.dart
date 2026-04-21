import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart' as geo;
import 'package:geolocator/geolocator.dart';

import '../../core/messages.dart';
import '../../presentation/widgets/toast.dart';
import '../services/location_services.dart';

class LocationServicesImpl extends LocationServices {
  final Messages _messages = Messages();

  @override
  Future<geo.Position> getCurrentPosition() async {
    bool serviceEnabled;
    geo.LocationPermission permission;
    serviceEnabled = await geo.Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      toastWidget(
          isError: true, message: _messages.locationServicesDisabledMessage);
    }

    permission = await geo.Geolocator.checkPermission();
    if (permission == geo.LocationPermission.denied) {
      permission = await geo.Geolocator.requestPermission();
      if (permission == geo.LocationPermission.denied) {
        toastWidget(
            isError: true, message: _messages.locationPermissionDeniedMessage);
      }
    }

    if (permission == geo.LocationPermission.deniedForever) {
      toastWidget(isError: true, message: "Location services are disabled.");
      toastWidget(
          isError: true, message: _messages.locationDeniedForeverMessage);
    }

    return await geo.Geolocator.getCurrentPosition();
  }

  Future<String> getLocationName() async {
    try {
      Position position = await getCurrentPosition();
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );
      Placemark place = placemarks[0];
      return "${place.locality}, ${place.country}";
    } catch (e) {
      return "Error: $e";
    }
  }
}
