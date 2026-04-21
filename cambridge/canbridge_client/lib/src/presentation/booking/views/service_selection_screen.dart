import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import '../controller/booking_controller.dart';
import '../models/service_booking.dart';

class ServiceSelectionScreen extends StatelessWidget {
  final BookingController controller;

  const ServiceSelectionScreen({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Services'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitDialog(context),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSelectedServicesSummary(context),
                const SizedBox(height: 16),
                _buildServiceOptions(context),
              ],
            ),
          ),
          _buildBottomBar(context),
        ],
      ),
    );
  }

  Widget _buildSelectedServicesSummary(BuildContext context) {
    return Obx(() {
      if (controller.selectedServices.isEmpty) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ColorConstants().primaryColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Selected Services (${controller.selectedServices.length})',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  'C\$${controller.totalPrice.value.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: ColorConstants().primaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: controller.selectedServices.map((service) {
                return Chip(
                  label: Text(service.title),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => controller.removeService(service.id),
                  backgroundColor: Colors.white,
                );
              }).toList(),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildServiceOptions(BuildContext context) {
    final services = _getAvailableServices();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Available Services',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ...services.map((service) => _buildServiceCard(context, service)),
      ],
    );
  }

  List<SelectedService> _getAvailableServices() {
    return [
      SelectedService(
        id: '1',
        title: 'Airport Pickup',
        price: 50.0,
        serviceType: ServiceType.airportPickup,
      ),
      SelectedService(
        id: '2',
        title: 'Ride',
        price: 30.0,
        serviceType: ServiceType.ride,
      ),
      SelectedService(
        id: '3',
        title: 'Accommodation',
        price: 100.0,
        serviceType: ServiceType.accommodation,
      ),
      SelectedService(
        id: '4',
        title: 'Paper Service',
        price: 25.0,
        serviceType: ServiceType.paperService,
      ),
      SelectedService(
        id: '5',
        title: 'Other Services',
        price: 20.0,
        serviceType: ServiceType.otherServices,
      ),
    ];
  }

  Widget _buildServiceCard(BuildContext context, SelectedService service) {
    return Obx(() {
      final isSelected = controller.isServiceSelected(service.id);

      return Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: InkWell(
          onTap: () => controller.toggleService(service),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ColorConstants().primaryColor
                        : Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getServiceIcon(service.serviceType),
                    color: isSelected ? Colors.white : Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Starting at \$${service.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Checkbox(
                  value: isSelected,
                  onChanged: (value) => controller.toggleService(service),
                  activeColor: ColorConstants().primaryColor,
                ),
              ],
            ),
          ),
        ),
      );
    });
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
        child: Obx(() => ElevatedButton(
              onPressed: controller.selectedServices.isEmpty
                  ? null
                  : () => controller.goToNextStep(),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                controller.selectedServices.isEmpty
                    ? 'Select at least one service'
                    : 'Continue with ${controller.selectedServices.length} service${controller.selectedServices.length > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            )),
      ),
    );
  }

  void _showExitDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'Are you sure you want to cancel? Your selections will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              controller.resetBooking();
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
