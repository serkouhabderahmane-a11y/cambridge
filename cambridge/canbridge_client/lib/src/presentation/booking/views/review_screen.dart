import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import '../controller/booking_controller.dart';
import '../models/service_booking.dart';

class ReviewScreen extends StatelessWidget {
  final BookingController controller;

  const ReviewScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review Booking'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => controller.goToPreviousStep(),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildBookingSummary(context),
                  const SizedBox(height: 24),
                  _buildServicesList(context),
                ],
              ),
            ),
          ),
          _buildBottomBar(context),
        ],
      ),
    );
  }

  Widget _buildBookingSummary(BuildContext context) {
    return Obx(() => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: ColorConstants().primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'C\$${controller.totalPrice.value.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${controller.selectedServices.length} service${controller.selectedServices.length > 1 ? 's' : ''}',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            ],
          ),
        ));
  }

  Widget _buildServicesList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Services',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Obx(() => Column(
              children: controller.selectedServices
                  .map((service) => _buildServiceCard(context, service))
                  .toList(),
            )),
      ],
    );
  }

  Widget _buildServiceCard(BuildContext context, SelectedService service) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      _getServiceIcon(service.serviceType),
                      color: ColorConstants().primaryColor,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      service.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
                Text(
                  'C\$${service.price.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: ColorConstants().primaryColor,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildServiceDetails(service),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceDetails(SelectedService service) {
    switch (service.serviceType) {
      case ServiceType.airportPickup:
        return _buildAirportPickupDetails(service.id);
      case ServiceType.ride:
        return _buildRideDetails(service.id);
      case ServiceType.accommodation:
        return _buildAccommodationDetails(service.id);
      case ServiceType.paperService:
        return _buildPaperServiceDetails(service.id);
      case ServiceType.otherServices:
        return _buildOtherServiceDetails(service.id);
    }
  }

  Widget _buildAirportPickupDetails(String serviceId) {
    final form = controller.airportForms[serviceId];
    if (form == null) return const SizedBox.shrink();

    return Column(
      children: [
        if (form.selectedDate != null)
          _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(form.selectedDate!)),
        _buildDetailRow('Time', form.selectedTime.format(Get.context!)),
        if (form.numberOfPassengers != null)
          _buildDetailRow('Passengers', '${form.numberOfPassengers}'),
        if (form.pickup != null)
          _buildDetailRow('Pickup', form.pickup!.address ?? 'Not set'),
        if (form.dropoff != null)
          _buildDetailRow('Drop-off', form.dropoff!.address ?? 'Not set'),
      ],
    );
  }

  Widget _buildRideDetails(String serviceId) {
    final form = controller.rideForms[serviceId];
    if (form == null) return const SizedBox.shrink();

    return Column(
      children: [
        if (form.selectedDate != null)
          _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(form.selectedDate!)),
        if (form.numberOfPassengers != null)
          _buildDetailRow('Passengers', '${form.numberOfPassengers}'),
        if (form.pickup != null)
          _buildDetailRow('From', form.pickup!.address ?? 'Not set'),
        if (form.dropoff != null)
          _buildDetailRow('To', form.dropoff!.address ?? 'Not set'),
      ],
    );
  }

  Widget _buildAccommodationDetails(String serviceId) {
    final form = controller.accommodationForms[serviceId];
    if (form == null) return const SizedBox.shrink();

    return Column(
      children: [
        if (form.checkInDate != null)
          _buildDetailRow('Check-in', DateFormat('MMM dd, yyyy').format(form.checkInDate!)),
        if (form.checkOutDate != null)
          _buildDetailRow('Check-out', DateFormat('MMM dd, yyyy').format(form.checkOutDate!)),
        if (form.numberOfGuests != null)
          _buildDetailRow('Guests', '${form.numberOfGuests}'),
        _buildDetailRow('Arrival Time', form.formattedArrivalTime),
      ],
    );
  }

  Widget _buildPaperServiceDetails(String serviceId) {
    final form = controller.paperServiceForms[serviceId];
    if (form == null) return const SizedBox.shrink();

    return Column(
      children: [
        if (form.startDate != null)
          _buildDetailRow('Start Date', DateFormat('MMM dd, yyyy').format(form.startDate!)),
        if (form.cityOfResidence != null)
          _buildDetailRow('City', form.cityOfResidence!.address ?? 'Not set'),
        if (form.selectedServices.isNotEmpty)
          _buildDetailRow('Services', form.selectedServices.join(', ')),
      ],
    );
  }

  Widget _buildOtherServiceDetails(String serviceId) {
    final form = controller.otherServiceForms[serviceId];
    if (form == null) return const SizedBox.shrink();

    return Column(
      children: [
        if (form.selectedDate != null)
          _buildDetailRow('Date', DateFormat('MMM dd, yyyy').format(form.selectedDate!)),
        if (form.notes != null && form.notes!.isNotEmpty)
          _buildDetailRow('Notes', form.notes!),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getServiceIcon(ServiceType type) {
    switch (type) {
      case ServiceType.airportPickup:
        return Icons.flight;
      case ServiceType.ride:
        return Icons.directions_car;
      case ServiceType.accommodation:
        return Icons.hotel;
      case ServiceType.paperService:
        return Icons.description;
      case ServiceType.otherServices:
        return Icons.more_horiz;
    }
  }

  Widget _buildBottomBar(BuildContext context) {
    return Obx(() {
      final isLoading = controller.isLoading.value;
      final hasError = controller.errorMessage.value.isNotEmpty;

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasError)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    controller.errorMessage.value,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                ),
              ElevatedButton(
                onPressed: isLoading
                    ? null
                    : () => controller.goToNextStep(),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                  backgroundColor: ColorConstants().primaryColor,
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Confirm Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
