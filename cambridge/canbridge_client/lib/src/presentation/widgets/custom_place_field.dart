import 'dart:async';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/domain/services/airport_place_service.dart';

class CustomPlaceField extends StatefulWidget {
  final String label;
  final String hint;
  final bool isAirportField;
  final ValueChanged<String> onPlaceSelected;
  final ValueChanged<String>? onPlaceRemoved;
  final TextEditingController? controller;
  final String Function(String)? validator;
  final bool enabled;

  const CustomPlaceField({
    Key? key,
    required this.label,
    required this.hint,
    this.isAirportField = false,
    required this.onPlaceSelected,
    this.onPlaceRemoved,
    this.controller,
    this.validator,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<CustomPlaceField> createState() => _CustomPlaceFieldState();
}

class _CustomPlaceFieldState extends State<CustomPlaceField> {
  late final TextEditingController _controller;
  bool _isLoading = false;
  String? _errorText;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      setState(() {
        _errorText = null;
      });
      
      if (widget.onPlaceRemoved != null && _controller.text.isEmpty) {
        widget.onPlaceRemoved!('');
      }
    });
  }

  Future<void> _onPlaceSelected(String placeId) async {
    if (placeId.isEmpty) return;

    setState(() => _isLoading = true);
    
    try {
      if (widget.isAirportField) {
        final placeDetails = await airportPlaceService.getPlaceDetails(placeId);
        
        if (placeDetails == null) {
          setState(() {
            _isLoading = false;
            _errorText = 'Error fetching place details.';
            _controller.clear();
          });
          return;
        }

        if (!placeDetails.isAirport) {
          setState(() {
            _isLoading = false;
            _errorText = 'Please select a valid airport.';
            _controller.clear();
          });
          return;
        }

        setState(() {
          _isLoading = false;
          _errorText = null;
        });
        
        widget.onPlaceSelected(placeDetails.description);
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
        _errorText = 'Error: $e';
      });
    }
  }

  Future<List<AirportPlaceResult>> _fetchPlacePredictions(String query) async {
    if (query.isEmpty) return [];

    try {
      return await airportPlaceService.searchAirports(
        query,
        countryRestriction: widget.isAirportField ? 'ca' : null,
      );
    } catch (e) {
      print('CustomPlaceField: Error fetching predictions: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _controller,
          enabled: widget.enabled,
          decoration: InputDecoration(
            hintText: widget.isAirportField 
              ? 'Search for an airport' 
              : widget.hint,
            border: const OutlineInputBorder(),
            suffixIcon: _controller.text.isNotEmpty && widget.onPlaceRemoved != null
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _controller.clear();
                    setState(() {
                      _errorText = null;
                    });
                    if (widget.onPlaceRemoved != null) {
                      widget.onPlaceRemoved!('');
                    }
                  },
                )
              : _isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            errorText: _errorText,
          ),
          onTap: () async {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              builder: (context) => FractionallySizedBox(
                heightFactor: 0.8,
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.place),
                      title: Text(
                        widget.isAirportField
                          ? 'Select an Airport'
                          : 'Select a Location',
                      ),
                    ),
                    const Divider(),
                    Expanded(
                      child: _controller.text.isEmpty
                        ? const Center(child: Text('Start typing to search'))
                        : FutureBuilder<List<AirportPlaceResult>>(
                            future: _fetchPlacePredictions(_controller.text),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) {
                                return const Center(child: CircularProgressIndicator());
                              }
                              
                              if (snapshot.hasError) {
                                return Center(child: Text('Error: ${snapshot.error}'));
                              }
                              
                              final predictions = snapshot.data ?? [];
                              
                              if (predictions.isEmpty) {
                                return Center(
                                  child: Text(
                                    widget.isAirportField 
                                      ? 'No airports found' 
                                      : 'No results found'
                                  ),
                                );
                              }
                              
                              return ListView(
                                children: predictions.map((prediction) {
                                  return ListTile(
                                    title: Text(prediction.description),
                                    onTap: () {
                                      Navigator.of(context).pop();
                                      _onPlaceSelected(prediction.placeId);
                                    },
                                  );
                                }).toList(),
                              );
                            },
                          ),
                    ),
                  ],
                ),
              ),
            );
          },
          readOnly: true,
        ),
        if (widget.validator != null && _controller.text.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(
              widget.validator!(_controller.text),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.red,
                  ),
            ),
          ),
      ],
    );
  }
}
