import 'package:flutter/material.dart';

class ColorConstants {
  Color primaryColor = Color(0xFF4A90E2);
  Color Lighprimary = Color(0xFFDDEEFF);
  Color backgroundcolor = Color(0xFFF3F2F8);
  Color borderColor = const Color(0xffCFD1D4);
  Color Greytext = const Color(0xff919191);

  Color secondaryColor = Colors.black;
  Color thirdColor = const Color(0xffFAFAFA);
  Color grey = Colors.grey;
  Color fourthColor = const Color(0xffECECEC);
  Color fifthColor = Colors.green;
  Color sixColor = const Color(0xffF1C21B);
  Color errorColor = Colors.red;
  Color screenColor = Colors.white;
}

String getIconForService(String service) {
  print(service.toLowerCase() + "xx");
  switch (service.toLowerCase()) {
    case "all services":
      return "assets/images/Xr.png";
    case "airport pickup":
      return "assets/images/airport-vector-icon-Photoroom.png";
    case "paper service":
      return "assets/images/paper-glyph-icon-design-vector-Photoroom.png";
    case "ride":
      return "assets/images/ride.png";
    case "rental services":
      return "assets/images/home10.png"; // <-- Add your actual rental image here
    case "accommodation assistance":
      return "assets/images/abdP9.png"; // <-- Add your actual accommodation image here
    case "others":
      return "assets/images/others.png";
    case "other services":
      return "assets/images/others.png";
    default:
      return "assets/images/flag.png"; // fallback
  }
}
