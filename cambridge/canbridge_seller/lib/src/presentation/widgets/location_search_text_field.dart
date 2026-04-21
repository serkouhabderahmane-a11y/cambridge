import 'package:flutter/material.dart';
import 'package:google_places_flutter/google_places_flutter.dart';

import '../../../main.dart';
import '../../core/color_constants.dart';
import 'package:geocoding/geocoding.dart';

class LocationSearchTextFieldWidget extends StatelessWidget {
  LocationSearchTextFieldWidget(
      {super.key,
      required this.controller,
      required this.isEnabled,
      this.GetLat,
      this.GetLong,
      this.Adress,
      required this.filledColor,
      this.onlyAirports = false});

  TextEditingController controller;
  bool isEnabled;
  Color filledColor;
  Function(String)? GetLat;
  Function(String)? GetLong;
  Function(String)? Adress;
  bool onlyAirports;

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: EdgeInsets.only(
            left: constants.responsivePadding20,
            right: constants.responsivePadding20,
            top: constants.responsivePadding15),
        child: GooglePlaceAutoCompleteTextField(
            textEditingController: controller,
            googleAPIKey: "AIzaSyCVgRxsFUXudZRBOCtja3AjV85Gr8VSiTc",
            itemClick: (prediction) {
              print(getCoordinatesFromAddress(prediction.description!));
              if (Adress != null) {
                Adress!(prediction.description.toString());
              }
              controller.text = prediction.description!;
              controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: prediction.description!.length));
            },
            itemBuilder: (context, DateRangePickerWeekNumberStyle, prediction) {
              return Container(
                  color: const Color.fromARGB(
                      255, 253, 253, 253), // 👈 White background
                  child: Column(
                    children: [
                      ListTile(
                        leading: Icon(
                          onlyAirports ? Icons.flight : Icons.location_on_rounded,
                          color: ColorConstants().primaryColor,
                        ),
                        title: Text(
                          prediction.description ?? '',
                          style: TextStyle(
                            fontSize: constants.responsiveFontSize16,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFF1A2B47),
                          ),
                        ),
                      ),
                      const Divider(height: 1),
                    ],
                  ));
            },
            inputDecoration: InputDecoration(
              fillColor: Colors.white,
              filled: true,
              isDense: true,
              prefixIcon: Icon(
                onlyAirports ? Icons.flight : Icons.location_on_rounded,
                color: ColorConstants().primaryColor,
              ),
              contentPadding: EdgeInsets.all(constants.responsivePadding20),
              hintText: onlyAirports ? "Search Airport" : "Search Location",
              hintStyle: TextStyle(
                  color: ColorConstants().secondaryColor,
                  fontSize: constants.responsiveFontSize16,
                  fontWeight: FontWeight.w400),
              enabledBorder: OutlineInputBorder(
                borderSide:
                    BorderSide(width: 0.5, color: ColorConstants().thirdColor),
                borderRadius: BorderRadius.circular(10),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                    width: 1.5, color: ColorConstants().primaryColor),
                borderRadius: BorderRadius.circular(10),
              ),
            )));
  }

  Future<Map<String, double>> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        Location location = locations.first;
        print(location.latitude);
        print(location.longitude);
        if (GetLat != null) {
          GetLat!(location.latitude.toString());
        }
        if (GetLat != null) {
          GetLong!(location.longitude.toString());
        }
        return {
          "latitude": location.latitude,
          "longitude": location.longitude,
        };
      } else {
        throw Exception("No location found for the provided address.");
      }
    } catch (e) {
      print("Error: $e");
      throw Exception("Failed to fetch coordinates.");
    }
  }
}
