import 'package:geolocator/geolocator.dart';

import '../../domain/services/location_services.dart';
import 'package:location/location.dart';
import 'package:geocoding/geocoding.dart' as geo;

class LocationController {
  final LocationServices locationServices;

  LocationController(this.locationServices);

  Future<Map<String, dynamic>> handleGettingLocationDetails() async {
    try {
      Location location = Location();

      // Check if location services are enabled
      bool serviceEnabled = await location.serviceEnabled();
      if (!serviceEnabled) {
        serviceEnabled = await location.requestService();
        if (!serviceEnabled) {
          throw Exception("Location services are disabled. 111111111");
        }
      }

      // Check location permissions
      PermissionStatus permissionGranted = await location.hasPermission();
      if (permissionGranted == PermissionStatus.denied) {
        permissionGranted = await location.requestPermission();
        if (permissionGranted != PermissionStatus.granted) {
          throw Exception("Location permissions are denied. 111111111");
        }
      }

      // Get current location
      LocationData locationData = await location.getLocation();

      // Use the geocoding package to get the location name
      List<geo.Placemark> placemarks = await geo.placemarkFromCoordinates(
        locationData.latitude!,
        locationData.longitude!,
      );

      // Extract the name or address from the placemarks
      String locationName = placemarks.isNotEmpty
          ? '${placemarks[0].locality}, ${placemarks[0].country}' // Customize as needed
          : 'Unknown Location';

      return {
        'name': locationName,
        'latitude': locationData.latitude,
        'longitude': locationData.longitude,
      };
    } catch (e) {
      throw Exception(" 111111111 Error while fetching location details: $e");
    }
  }

  Future<String> handleGettingLocationName() async {
    return await locationServices.getLocationName();
  }
}
