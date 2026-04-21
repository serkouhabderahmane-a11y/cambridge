import 'dart:convert';
import 'dart:io';

import 'package:canbridge_seller_clean/src/data/models/order_details.dart';
import 'package:canbridge_seller_clean/src/presentation/widgets/toast.dart';
import 'package:file_picker/file_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

import '/src/presentation/controllers/location_controller.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as lg;
import 'package:dio/dio.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../widgets/text_button.dart';
import '../../../widgets/text_field.dart';

class ProofWidget extends StatefulWidget {
  ProofWidget(
      {super.key,
      required this.proof,
      required this.location,
      required this.txt,
      required this.orderId,
      required this.milestone,
      required this.latitude,
      required this.longitude,
      required this.locationName,
      required this.approuve});
  Proof? proof;
  final String orderId;
  bool location;
  String txt;
  String milestone;
  double latitude;
  double longitude;
  String locationName;
  Function() approuve;
  @override
  State<ProofWidget> createState() => _ProofWidgetState();
}

class _ProofWidgetState extends State<ProofWidget> {
  final TextEditingController descriptionController = TextEditingController();
  File? selectedFile;
  bool newproof = true;
  bool isLocationLoading = false;
  bool isLoading = false;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    descriptionController.text = widget.proof?.text ?? "";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
        //left: constants.responsivePadding20,
        //right: constants.responsivePadding20,
        top: constants.responsivePadding10,
        bottom: constants.responsivePadding10,
      ),
      decoration: BoxDecoration(
        color: ColorConstants().screenColor,
        borderRadius: BorderRadius.circular(10),
        border: Border(
          top: BorderSide(
            color: ColorConstants()
                .primaryColor
                .withOpacity(0.5), // Top border color
            width: 1, // Top border width
          ),
        ),
      ),
      child: newproof
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.all(constants.responsivePadding20),
                  child: Text(
                    //  widget.location ? "Location Proof" : "Image Proof",
                    "submit milestone proof",
                    style: TextStyle(
                      color: ColorConstants().primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: constants.responsiveFontSize18,
                    ),
                  ),
                ),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 0),
                    child: TextFieldWidget(
                      hintText: "Description",
                      controller: descriptionController,
                      isPassword: false,
                      validationFunction: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Description is required';
                        }
                        return null;
                      },
                      textInputType: TextInputType.emailAddress,
                      textFieldWidth: MediaQuery.of(context).size.width,
                      onValueChange: (value) {},
                      maxLines: 2,
                      borderCircular: 10,
                      icon: Icon(
                        Icons.email_outlined,
                        color: ColorConstants().secondaryColor,
                      ),
                      showIcon: false,
                      isEnabled: true,
                      filledColor: ColorConstants().thirdColor,
                    )),
                _buildLocationInfo("Current Location", widget.locationName.isNotEmpty ? widget.locationName : "Loading..."),
                _buildFileUploadSection(),
                _buildTextButton(
                  text: 'View user location Map',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LocationPage(
                        paramLat: widget.latitude,
                        paramLng: widget.longitude,
                      ),
                    ),
                  ),
                  isFilled: false,
                  icon: Icons.location_on,
                ),
                SizedBox(height: 10),
                isLoading
                    ? CircularProgressIndicator(
                        color: ColorConstants().primaryColor,
                      ) // Show loading spinner
                    : _buildTextButton(
                        text: 'Submit',
                        onPressed: _handleSubmit,
                        isFilled: true,
                        icon: Icons.check,
                      ),
                SizedBox(height: 20),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.all(constants.responsivePadding20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        // widget.location ? "Location Proof" : "Image Proof",
                        "Milestone completed",
                        style: TextStyle(
                            color: ColorConstants().primaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: constants.responsiveFontSize18),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Completed",
                            style: TextStyle(
                                fontSize: constants.responsiveFontSize12,
                                fontWeight: FontWeight.w500,
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.3)),
                          ),
                          Text(
                            widget.proof?.created ?? "",
                            style: TextStyle(
                                fontSize: constants.responsiveFontSize14,
                                fontWeight: FontWeight.w500,
                                color: ColorConstants().fifthColor),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                TextFieldWidget(
                  hintText: "Description",
                  controller: descriptionController,
                  isPassword: false,
                  validationFunction: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Description is required';
                    }
                    return null;
                  },
                  textInputType: TextInputType.emailAddress,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  onValueChange: (value) {},
                  maxLines: 2,
                  borderCircular: 10,
                  icon: Icon(
                    Icons.email_outlined,
                    color: ColorConstants().secondaryColor,
                  ),
                  showIcon: false,
                  isEnabled: false,
                  filledColor: ColorConstants().thirdColor,
                ),
                if (widget.location)
                  Padding(
                    padding: EdgeInsets.all(constants.responsivePadding20),
                    child: Text(
                      "Poof location : ${widget.proof?.locationName ?? ""}",
                      style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: constants.responsiveFontSize14),
                    ),
                  ),
                if (!widget.location)
                  Padding(
                    padding: EdgeInsets.all(constants.responsivePadding20),
                    child: Row(
                      children: [
                        // Check if proofFile is available in widget or the local variable
                        if ((widget.proof?.proofFile ?? selectedFile) != null)
                          Container(
                            height: 80,
                            width: MediaQuery.of(context).size.width * 0.3,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: ColorConstants()
                                    .secondaryColor
                                    .withOpacity(0.2),
                              ),
                            ),
                            child: ((widget.proof?.proofFile ?? selectedFile)
                                        .toString()
                                        .endsWith('.pdf')) ??
                                    false
                                ? pdf.PDFView(
                                    filePath: widget.proof?.proofFile ??
                                        selectedFile?.path,
                                    enableSwipe: true,
                                    swipeHorizontal: true,
                                    autoSpacing: false,
                                    pageFling: true,
                                  )
                                : selectedFile != null
                                    ? Image.file(
                                        selectedFile!,
                                        fit: BoxFit.cover,
                                      )
                                    : Image.network(
                                        widget.proof?.proofFile ?? "",
                                        fit: BoxFit.cover,
                                      ),
                          ),

                        const Spacer(),
                        Padding(
                          padding: EdgeInsets.only(
                              right: constants.responsivePadding20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              InkWell(
                                onTap: () {
                                  if (widget.proof?.proofFile != null) {
                                    showDialog(
                                        context: context,
                                        builder: (context) => Dialog(
                                              child: Container(
                                                padding: EdgeInsets.all(
                                                    constants
                                                        .responsivePadding20),
                                                decoration: BoxDecoration(
                                                    color: ColorConstants()
                                                        .screenColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10)),
                                                child: widget.proof?.proofFile
                                                            .toString()
                                                            .endsWith('.pdf') ??
                                                        false
                                                    ? pdf.PDFView(
                                                        filePath: widget
                                                            .proof?.proofFile,
                                                        enableSwipe: true,
                                                        swipeHorizontal: true,
                                                        autoSpacing: false,
                                                        pageFling: true,
                                                      )
                                                    : Image.network(
                                                        widget.proof
                                                                ?.proofFile ??
                                                            "",
                                                        fit: BoxFit.cover,
                                                      ),
                                              ),
                                            ));
                                  } else {
                                    showDialog(
                                      context: context,
                                      builder: (context) => Dialog(
                                        child: Container(
                                          height: 400, // Adjust height
                                          width: 300, // Adjust width
                                          padding: EdgeInsets.all(20),
                                          decoration: BoxDecoration(
                                            color: Colors
                                                .white, // Dialog background color
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.stretch,
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  child: FlutterMap(
                                                    options: MapOptions(
                                                        initialCenter: lg.LatLng(
                                                            double.parse(widget
                                                                    .proof
                                                                    ?.coordinates
                                                                    ?.latitude ??
                                                                '56.1304'),
                                                            double.parse(widget
                                                                    .proof
                                                                    ?.coordinates
                                                                    ?.latitude ??
                                                                '56.1304')),
                                                        minZoom: 10,
                                                        initialZoom: 10),
                                                    children: [
                                                      TileLayer(
                                                        urlTemplate:
                                                            'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                                                        subdomains: [
                                                          'a',
                                                          'b',
                                                          'c'
                                                        ],
                                                      ),
                                                      MarkerLayer(
                                                        markers: [
                                                          Marker(
                                                            width: 80.0,
                                                            height: 80.0,
                                                            point: lg.LatLng(
                                                                double.parse(widget
                                                                        .proof
                                                                        ?.coordinates
                                                                        ?.latitude ??
                                                                    '56.1304'),
                                                                double.parse(widget
                                                                        .proof
                                                                        ?.coordinates
                                                                        ?.latitude ??
                                                                    '56.1304')), // Marker position
                                                            child: Icon(
                                                              Icons
                                                                  .location_pin,
                                                              color: Colors.red,
                                                              size: 30,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              SizedBox(height: 10),
                                              ElevatedButton(
                                                onPressed: () {
                                                  Navigator.of(context)
                                                      .pop(); // Close the dialog
                                                },
                                                child: Text('Close'),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(5),
                                      border: Border.all(
                                          color:
                                              ColorConstants().primaryColor)),
                                  child: Icon(
                                    widget.location
                                        ? Icons.location_on
                                        : widget.proof?.proofFile == null
                                            ? Icons.format_color_text
                                            : Icons.remove_red_eye,
                                    color: ColorConstants().primaryColor,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 10,
                              ),
                              Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                        color: ColorConstants().primaryColor)),
                                child: Icon(
                                  Icons.file_download_outlined,
                                  color: ColorConstants().primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                /*  Center(
                  child: TextButtonWidget(
                    buttonWidth: MediaQuery.of(context).size.width * 0.3,
                    function: () async {},
                    text: 'Submit',
                    fontSize: constants.responsiveFontSize14,
                    padding: constants.responsivePadding5,
                    hasShadow: false,
                    isFilled: true,
                    buttonColor: ColorConstants().primaryColor,
                  ),
                ),*/
                const SizedBox(
                  height: 20,
                )
              ],
            ),
    );
  }

  Widget _buildLocationInfo(String title, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(
          vertical: 5, horizontal: constants.responsivePadding20),
      child: Text(
        "$title: $value",
        style: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: constants.responsiveFontSize14,
        ),
      ),
    );
  }

  Widget _buildFileUploadSection() {
    return Padding(
      padding: EdgeInsets.all(constants.responsivePadding20),
      child: InkWell(
        onTap: _pickFile,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(constants.responsivePadding20),
          decoration: BoxDecoration(
            border: Border.all(
              color: ColorConstants()
                  .primaryColor
                  .withOpacity(0.7), // Clickable indication
              width: 1.5,
            ),
            borderRadius: BorderRadius.circular(10),
            color: ColorConstants()
                .screenColor
                .withOpacity(0.1), // Slight background change
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (selectedFile != null)
                _buildFilePreview(), // Show preview if a file is selected
              if (selectedFile == null) ...[
                Icon(Icons.cloud_upload,
                    size: 40, color: ColorConstants().primaryColor),
                SizedBox(height: 10),
                Text(
                  "Click to Upload Your Document",
                  style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: constants.responsiveFontSize14,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  "Supported: PDF, PNG",
                  style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontSize: constants.responsiveFontSize12,
                  ),
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFilePreview() {
    return Container(
      height: 80,
      width: MediaQuery.of(context).size.width * 0.3,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: ColorConstants().secondaryColor.withOpacity(0.2)),
      ),
      child: selectedFile!.path.endsWith('.pdf')
          ? pdf.PDFView(
              filePath: selectedFile!.path,
              enableSwipe: true,
              swipeHorizontal: true,
            )
          : Image.file(
              selectedFile!,
              fit: BoxFit.cover,
            ),
    );
  }

  Widget _buildTextButton({
    required String text,
    required VoidCallback onPressed,
    required bool isFilled,
    IconData? icon,
  }) {
    return TextButtonWidget(
      buttonWidth: MediaQuery.of(context).size.width * 0.5,
      function: onPressed,
      text: text,
      fontSize: constants.responsiveFontSize14,
      padding: constants.responsivePadding5,
      hasShadow: false,
      isFilled: isFilled,
      buttonColor: ColorConstants().primaryColor,
      icon: icon,
    );
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'png', 'pdf'],
    );

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> _handleSubmit() async {
    setState(() {
      isLoading = true; // Set loading to true when the button is clicked
    });

    // Check if required fields are filled
    if (descriptionController.text.isEmpty) {
      toastWidget(isError: true, message: "Description is missing");
      setState(() {
        isLoading = false; // Reset loading when missing information
      });
      print("Error: Description is missing.");
      return; // Exit function early if there's a missing field
    }

    if (selectedFile == null) {
      toastWidget(isError: true, message: "File is missing");
      setState(() {
        isLoading = false; // Reset loading when missing information
      });
      print("Error: File is missing.");
      return; // Exit function early if there's a missing file
    }

    if (widget.locationName.isEmpty) {
      toastWidget(isError: true, message: "Location is missing");
      setState(() {
        isLoading = false;
      });
      print("Error: Location is missing.");
      return;
    }

    // Proceed with the API call if all required fields are present
    String baseUrl = "https://canbridge.devarch-digital.com/api";
    var uri = Uri.parse(
        '$baseUrl/provider/order/milestone/${widget.milestone}/order/${widget.orderId}');

    print("Sending request to $uri");

    try {
      var request = http.MultipartRequest('POST', uri)
        ..headers.addAll({
          'Authorization': 'Bearer ${constants.token}',
        });

      // Add text fields
      request.fields['type'] = 'image';
      request.fields['text'] = descriptionController.text;
      request.fields['proof[location_name]'] = widget.locationName;
      request.fields['proof[coordinates][latitude]'] = widget.latitude.toString();
      request.fields['proof[coordinates][longitude]'] = widget.longitude.toString();
      print("Request fields added: ${request.fields}");

      // Send the file if selected
      if (selectedFile != null) {
        final fileBytes = await File(selectedFile!.path).readAsBytes();
        var file = http.MultipartFile.fromBytes('proof', fileBytes,
            filename: selectedFile!.path.split('/').last);
        request.files.add(file);
        print("File added: ${file.filename}");
      }

      // Send the request
      final response = await request.send();
      print("Response status: ${response.statusCode}");

      // Get the response body as text
      final responseText = await response.stream.bytesToString();
      print("Response body: $responseText");

      if (response.statusCode == 200 || response.statusCode == 201) {
        setState(() {
          widget.proof = Proof(
            text: descriptionController.text,
            locationName: widget.locationName,
            proofFile: selectedFile?.path ?? '',
            coordinates: Coordinates(
              latitude: widget.latitude.toString(),
              longitude: widget.longitude.toString(),
            ),
          );
          newproof = false;
          isLoading = false; // Reset loading when request completes
        });
        widget.approuve();
        print("Request successful.");
      } else {
        setState(() {
          isLoading = false; // Reset loading if error occurs
        });
        print("Request failed with status: ${response.statusCode}");
        throw Exception(
            "Error: ${response.statusCode} - ${response.reasonPhrase}");
      }
    } catch (error) {
      setState(() {
        isLoading = false; // Reset loading if exception occurs
      });
      print("Error during request: $error");
    }
  }
}

class LocationPage extends StatefulWidget {
  final double paramLat;
  final double paramLng;

  const LocationPage({Key? key, required this.paramLat, required this.paramLng})
      : super(key: key);

  @override
  _LocationPageState createState() => _LocationPageState();
}

class _LocationPageState extends State<LocationPage> {
  Position? _currentPosition;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied.';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPosition = position;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      debugPrint("Error getting location: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("User Location & Destination")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _currentPosition == null
              ? const Center(child: Text("Could not fetch location."))
              : FlutterMap(
                  options: MapOptions(
                    initialCenter: lg.LatLng(_currentPosition!.latitude,
                        _currentPosition!.longitude),
                    initialZoom: 13.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png",
                      subdomains: ['a', 'b', 'c'],
                      tileProvider: NetworkTileProvider(),
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: lg.LatLng(_currentPosition!.latitude,
                              _currentPosition!.longitude),
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.location_on,
                            color: Colors.blue,
                            size: 40,
                          ),
                        ),
                        Marker(
                          point: lg.LatLng(widget.paramLat, widget.paramLng),
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
    );
  }
}
