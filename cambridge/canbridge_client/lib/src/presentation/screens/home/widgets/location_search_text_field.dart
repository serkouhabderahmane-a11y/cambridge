import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/domain/services/airport_place_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:geocoding/geocoding.dart' as lc;

class LocationSearchTextFieldWidget extends StatefulWidget {
  const LocationSearchTextFieldWidget({
    super.key,
    required this.controller,
    required this.onLocationSelected,
    this.focusNode,
    this.pickupLocation = false,
    this.filledColor = Colors.white,
    this.disablePadding = false,
    this.onlyAirports,
  });

  final Function(Location) onLocationSelected;
  final TextEditingController controller;
  final bool pickupLocation;
  final FocusNode? focusNode;
  final Color filledColor;
  final bool disablePadding;
  final bool? onlyAirports;

  @override
  State<LocationSearchTextFieldWidget> createState() =>
      _LocationSearchTextFieldWidgetState();
}

class _LocationSearchTextFieldWidgetState
    extends State<LocationSearchTextFieldWidget> {
  @override
  Widget build(BuildContext context) {
    final isAirport = widget.onlyAirports ?? false;
    
    final field = TextField(
      controller: widget.controller,
      readOnly: true,
      onTap: () async {
        Location result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SelectLocationPage(
              onlyAirports: isAirport,
            ),
          ),
        );

        widget.controller.text = result.address ?? "";
        widget.onLocationSelected(result);
      },
      decoration: InputDecoration(
        fillColor: widget.filledColor,
        filled: true,
        isDense: true,
        prefixIcon: Icon(
          isAirport ? Icons.flight : Icons.location_on_rounded,
          color: ColorConstants().primaryColor,
        ),
        contentPadding: const EdgeInsets.all(16),
        hintText: isAirport ? "Search Airport" : "Search Location",
        hintStyle: TextStyle(
          color: ColorConstants().secondaryColor,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide:
              BorderSide(width: 0.5, color: ColorConstants().thirdColor),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide:
              BorderSide(width: 1.5, color: ColorConstants().primaryColor),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );

    return widget.disablePadding
        ? field
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: field,
          );
  }
}

class SelectLocationPage extends StatefulWidget {
  final bool onlyAirports;
  const SelectLocationPage({super.key, this.onlyAirports = false});

  @override
  State<SelectLocationPage> createState() => _SelectLocationPageState();
}

class _SelectLocationPageState extends State<SelectLocationPage> {
  late GoogleMapController _mapController;
  late FocusNode _searchFocusNode;

  LatLng _selectedPosition = const LatLng(53.5444, -113.4909);
  LatLng _cameraTarget = const LatLng(53.5444, -113.4909);

  final TextEditingController _searchController = TextEditingController();
  String _address = "";

  bool _mapReady = false;
  bool _isCameraMoving = false;

  List<AirportPlaceResult> _airportPredictions = [];
  bool _isSearching = false;
  String? _searchError;

  @override
  void initState() {
    super.initState();
    _searchFocusNode = FocusNode();
    _searchFocusNode.addListener(_onFocusChanged);
    _initLocation();
    _searchController.addListener(_onSearchTextChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchTextChanged);
    _searchController.dispose();
    _searchFocusNode.removeListener(_onFocusChanged);
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_searchFocusNode.hasFocus) {
      setState(() {
        _airportPredictions = [];
        _searchError = null;
      });
    }
  }

  void _onSearchTextChanged() {
    if (_searchController.text.isEmpty) {
      setState(() {
        _airportPredictions = [];
        _searchError = null;
      });
      return;
    }

    if (widget.onlyAirports && _searchFocusNode.hasFocus) {
      _searchAirports(_searchController.text);
    }
  }

  Future<void> _searchAirports(String query) async {
    if (query.length < 2) {
      setState(() {
        _airportPredictions = [];
      });
      return;
    }

    if (!_searchFocusNode.hasFocus) {
      return;
    }

    setState(() {
      _isSearching = true;
      _searchError = null;
    });

    try {
      final predictions = await airportPlaceService.searchAirports(
        query,
        countryRestriction: 'ca',
      );

      if (mounted && _searchFocusNode.hasFocus) {
        setState(() {
          _airportPredictions = predictions;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted && _searchFocusNode.hasFocus) {
        setState(() {
          _searchError = 'Error searching airports';
          _isSearching = false;
        });
      }
    }
  }

  Future<void> _initLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _selectedPosition = LatLng(pos.latitude, pos.longitude);
      _cameraTarget = _selectedPosition;

      if (_mapReady) {
        _mapController.animateCamera(
          CameraUpdate.newLatLngZoom(_selectedPosition, 15),
        );
      }

      setState(() {});
    } catch (_) {}
  }

  Future<void> _updateAddressFromCoords(LatLng pos) async {
    try {
      final placemarks =
          await lc.placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() {
          _address =
              "${p.name}, ${p.locality}, ${p.administrativeArea}, ${p.country}";
        });
      }
    } catch (_) {}
  }

  Future<void> _moveToAddress(String address) async {
    try {
      final locations = await lc.locationFromAddress(address);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        final pos = LatLng(loc.latitude, loc.longitude);

        _mapController.animateCamera(
          CameraUpdate.newLatLngZoom(pos, 15),
        );

        _cameraTarget = pos;
      }
    } catch (_) {}
  }

  void _onAirportSelected(AirportPlaceResult prediction) async {
    _searchController.text = prediction.description;
    
    setState(() {
      _airportPredictions = [];
      _searchError = null;
    });
    FocusScope.of(context).unfocus();
    _searchFocusNode.unfocus();
    
    final details = await airportPlaceService.getPlaceDetails(prediction.placeId);
    
    if (details != null && details.latitude != null && details.longitude != null) {
      final pos = LatLng(details.latitude!, details.longitude!);
      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(pos, 15),
      );
      _cameraTarget = pos;
    } else {
      await _moveToAddress(prediction.description);
    }
  }

  Widget _centerPin() {
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/pin location.png',
              width: 65,
              height: 65,
            ),
            const SizedBox(height: 52),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.onlyAirports ? "Select Airport" : "Select Location"),
        centerTitle: true,
        backgroundColor: ColorConstants().primaryColor,
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedPosition,
              zoom: 15,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              _mapReady = true;
            },
            onCameraMoveStarted: () {
              setState(() => _isCameraMoving = true);
            },
            onCameraMove: (pos) {
              _cameraTarget = pos.target;
            },
            onCameraIdle: () async {
              setState(() {
                _isCameraMoving = false;
                _selectedPosition = _cameraTarget;
              });
              await _updateAddressFromCoords(_selectedPosition);
            },
          ),
          _centerPin(),
          Positioned(
            top: 20,
            left: 16,
            right: 16,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (widget.onlyAirports)
                    TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      decoration: InputDecoration(
                        hintText: "Search airport...",
                        prefixIcon: Icon(Icons.flight),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                      onChanged: (value) {
                        if (value.length >= 2 && _searchFocusNode.hasFocus) {
                          _searchAirports(value);
                        } else if (value.isEmpty) {
                          setState(() {
                            _airportPredictions = [];
                            _searchError = null;
                          });
                        }
                      },
                    )
                  else
                    GooglePlaceAutoCompleteTextField(
                      textEditingController: _searchController,
                      focusNode: _searchFocusNode,
                      googleAPIKey: "AIzaSyCVgRxsFUXudZRBOCtja3AjV85Gr8VSiTc",
                      countries: const ["CA"],
                      itemClick: (prediction) async {
                        final desc = prediction.description!;
                        _searchController.text = desc;
                        FocusScope.of(context).unfocus();
                        await _moveToAddress(desc);
                        setState(() {
                          _airportPredictions = [];
                          _searchError = null;
                        });
                      },
                      inputDecoration: InputDecoration(
                        hintText: "Search location...",
                        prefixIcon: Icon(Icons.search),
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      ),
                    ),
                  if (widget.onlyAirports && _searchFocusNode.hasFocus && _airportPredictions.isNotEmpty)
                    _buildAirportPredictionsList(),
                ],
              ),
            ),
          ),
          if (_isCameraMoving)
            Positioned(
              top: MediaQuery.of(context).size.height / 2 - 110,
              left: 0,
              right: 0,
              child: const Center(
                child: Text(
                  "",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: () {
                Navigator.pop(
                  context,
                  Location(
                    address: _address.isEmpty ? "Unknown location" : _address,
                    latitude: _selectedPosition.latitude,
                    longitude: _selectedPosition.longitude,
                  ),
                );
              },
              child: const Text(
                "Confirm Location",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAirportPredictionsList() {
    final bool hasSearched = !_isSearching && _searchController.text.length >= 2;

    if (_isSearching) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_searchError != null) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: Text(
          _searchError!,
          style: const TextStyle(color: Colors.red),
        ),
      );
    }

    if (_airportPredictions.isEmpty && hasSearched) {
      return Container(
        padding: const EdgeInsets.all(16),
        child: const Text('No airports found'),
      );
    }

    if (_airportPredictions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 200),
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.zero,
        itemCount: _airportPredictions.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final prediction = _airportPredictions[index];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.flight, size: 20),
            title: Text(
              prediction.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => _onAirportSelected(prediction),
          );
        },
      ),
    );
  }

  bool _isAirportDescription(String description) {
    final airportKeywords = [
      'airport',
      'aéroport',
      'aeroport',
      'مطار',
      'flughafen',
      'aeropuerto',
      'aeroporto',
    ];

    for (final keyword in airportKeywords) {
      if (description.contains(keyword)) {
        return true;
      }
    }

    final airportCodePattern = RegExp(r'\b[A-Z]{3}\b');
    return airportCodePattern.hasMatch(description);
  }
}
