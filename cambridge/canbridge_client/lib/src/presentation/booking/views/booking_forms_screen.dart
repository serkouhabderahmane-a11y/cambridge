import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import '../controller/booking_controller.dart';
import '../models/service_booking.dart';
import '../models/forms/forms.dart';

class BookingFormsScreen extends StatefulWidget {
  final BookingController controller;

  const BookingFormsScreen({
    super.key,
    required this.controller,
  });

  @override
  State<BookingFormsScreen> createState() => _BookingFormsScreenState();
}

class _BookingFormsScreenState extends State<BookingFormsScreen> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => widget.controller.goToPreviousStep(),
        ),
      ),
      body: Column(
        children: [
          _buildProgressIndicator(),
          Expanded(
            child: _buildFormPages(),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Obx(() {
      final services = widget.controller.selectedServices;
      final currentIndex = widget.controller.currentFormIndex.value;

      return Container(
        padding: const EdgeInsets.all(16),
        color: Colors.white,
        child: Row(
          children: List.generate(services.length, (index) {
            final isCompleted = index < currentIndex;
            final isCurrent = index == currentIndex;

            return Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 2),
                height: 4,
                decoration: BoxDecoration(
                  color: isCompleted || isCurrent
                      ? ColorConstants().primaryColor
                      : Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            );
          }),
        ),
      );
    });
  }

  Widget _buildFormPages() {
    return Obx(() {
      final services = widget.controller.selectedServices;
      final currentIndex = widget.controller.currentFormIndex.value;

      return PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: services.length,
        onPageChanged: (index) {
          widget.controller.currentFormIndex.value = index;
        },
        itemBuilder: (context, index) {
          final service = services[index];
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  service.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Service ${index + 1} of ${services.length}',
                  style: TextStyle(
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 24),
                _buildServiceForm(service),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildServiceForm(SelectedService service) {
    switch (service.serviceType) {
      case ServiceType.airportPickup:
        return _AirportPickupForm(
          service: service,
          controller: widget.controller,
        );
      case ServiceType.ride:
        return _RideForm(
          service: service,
          controller: widget.controller,
        );
      case ServiceType.accommodation:
        return _AccommodationForm(
          service: service,
          controller: widget.controller,
        );
      case ServiceType.paperService:
        return _PaperServiceForm(
          service: service,
          controller: widget.controller,
        );
      case ServiceType.otherServices:
        return _OtherServicesForm(
          service: service,
          controller: widget.controller,
        );
    }
  }

  Widget _buildBottomBar() {
    return Obx(() {
      final services = widget.controller.selectedServices;
      final currentIndex = widget.controller.currentFormIndex.value;
      final isLast = currentIndex == services.length - 1;
      final formData = widget.controller.airportForms[services[currentIndex].id];
      
      bool isFormValid = false;
      if (formData != null) {
        isFormValid = formData.isValid;
      }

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
          child: Row(
            children: [
              if (currentIndex > 0)
                Expanded(
                  child: OutlinedButton(
                    onPressed: _goToPreviousForm,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 56),
                    ),
                    child: const Text('Previous'),
                  ),
                ),
              if (currentIndex > 0) const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: isFormValid ? _goToNextForm : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(0, 56),
                    backgroundColor: ColorConstants().primaryColor,
                  ),
                  child: Text(isLast ? 'Review Booking' : 'Next'),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  void _goToNextForm() {
    final services = widget.controller.selectedServices;
    final currentIndex = widget.controller.currentFormIndex.value;

    if (currentIndex < services.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      widget.controller.currentFormIndex.value = currentIndex + 1;
    } else {
      widget.controller.goToNextStep();
    }
  }

  void _goToPreviousForm() {
    final currentIndex = widget.controller.currentFormIndex.value;
    if (currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
      widget.controller.currentFormIndex.value = currentIndex - 1;
    } else {
      widget.controller.goToPreviousStep();
    }
  }
}

class _AirportPickupForm extends StatelessWidget {
  final SelectedService service;
  final BookingController controller;

  const _AirportPickupForm({
    required this.service,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final form = controller.airportForms[service.id] ?? AirportPickupFormData();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormField(
            label: 'Date',
            error: form.errors['date'],
            child: _DatePickerField(
              value: form.selectedDate,
              hint: 'Select date',
              onChanged: (date) {
                controller.airportForms[service.id] = form.copyWith(selectedDate: date);
              },
            ),
          ),
          const SizedBox(height: 16),
          _FormField(
            label: 'Time of Arrival',
            error: form.errors['time'],
            child: _TimePickerField(
              value: form.selectedTime,
              onChanged: (time) {
                controller.airportForms[service.id] = form.copyWith(selectedTime: time);
              },
            ),
          ),
          const SizedBox(height: 16),
          _FormField(
            label: 'Number of Passengers',
            error: form.errors['passengers'],
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter number of passengers',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                controller.airportForms[service.id] = form.copyWith(
                  numberOfPassengers: int.tryParse(value),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _RideForm extends StatelessWidget {
  final SelectedService service;
  final BookingController controller;

  const _RideForm({
    required this.service,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final form = controller.rideForms[service.id] ?? RideFormData();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormField(
            label: 'Date',
            error: form.errors['date'],
            child: _DatePickerField(
              value: form.selectedDate,
              hint: 'Select date',
              onChanged: (date) {
                controller.rideForms[service.id] = form.copyWith(selectedDate: date);
              },
            ),
          ),
          const SizedBox(height: 16),
          _FormField(
            label: 'Number of Passengers',
            error: form.errors['passengers'],
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter number of passengers',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                controller.rideForms[service.id] = form.copyWith(
                  numberOfPassengers: int.tryParse(value),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _AccommodationForm extends StatelessWidget {
  final SelectedService service;
  final BookingController controller;

  const _AccommodationForm({
    required this.service,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final form = controller.accommodationForms[service.id] ?? AccommodationFormData();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormField(
            label: 'Check-in Date',
            error: form.errors['checkInDate'],
            child: _DatePickerField(
              value: form.checkInDate,
              hint: 'Select check-in date',
              onChanged: (date) {
                controller.accommodationForms[service.id] = form.copyWith(checkInDate: date);
              },
            ),
          ),
          const SizedBox(height: 16),
          _FormField(
            label: 'Check-out Date',
            error: form.errors['checkOutDate'],
            child: _DatePickerField(
              value: form.checkOutDate,
              hint: 'Select check-out date',
              onChanged: (date) {
                controller.accommodationForms[service.id] = form.copyWith(checkOutDate: date);
              },
            ),
          ),
          const SizedBox(height: 16),
          _FormField(
            label: 'Number of Guests',
            error: form.errors['guests'],
            child: TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter number of guests',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                controller.accommodationForms[service.id] = form.copyWith(
                  numberOfGuests: int.tryParse(value),
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _PaperServiceForm extends StatelessWidget {
  final SelectedService service;
  final BookingController controller;

  const _PaperServiceForm({
    required this.service,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final form = controller.paperServiceForms[service.id] ?? PaperServiceFormData();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormField(
            label: 'Start Date',
            error: form.errors['date'],
            child: _DatePickerField(
              value: form.startDate,
              hint: 'Select start date',
              onChanged: (date) {
                controller.paperServiceForms[service.id] = form.copyWith(startDate: date);
              },
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Select Services',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ...List.generate(form.availableServices.length, (index) {
            return CheckboxListTile(
              title: Text(form.availableServices[index]),
              value: form.selectedServiceIndexes.contains(index),
              onChanged: (selected) {
                final newIndexes = List<int>.from(form.selectedServiceIndexes);
                if (selected == true) {
                  newIndexes.add(index);
                } else {
                  newIndexes.remove(index);
                }
                controller.paperServiceForms[service.id] = form.copyWith(
                  selectedServiceIndexes: newIndexes,
                );
              },
            );
          }),
        ],
      );
    });
  }
}

class _OtherServicesForm extends StatelessWidget {
  final SelectedService service;
  final BookingController controller;

  const _OtherServicesForm({
    required this.service,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final form = controller.otherServiceForms[service.id] ?? OtherServicesFormData();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _FormField(
            label: 'Date',
            error: form.errors['date'],
            child: _DatePickerField(
              value: form.selectedDate,
              hint: 'Select date',
              onChanged: (date) {
                controller.otherServiceForms[service.id] = form.copyWith(selectedDate: date);
              },
            ),
          ),
          const SizedBox(height: 16),
          _FormField(
            label: 'Notes',
            error: form.errors['notes'],
            child: TextField(
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Describe the service you need...',
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                controller.otherServiceForms[service.id] = form.copyWith(notes: value);
              },
            ),
          ),
        ],
      );
    });
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final String? error;
  final Widget child;

  const _FormField({
    required this.label,
    this.error,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        child,
        if (error != null) ...[
          const SizedBox(height: 4),
          Text(
            error!,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class _DatePickerField extends StatelessWidget {
  final DateTime? value;
  final String hint;
  final ValueChanged<DateTime> onChanged;

  const _DatePickerField({
    required this.value,
    required this.hint,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: value ?? DateTime.now(),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (date != null) onChanged(date);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              value != null
                  ? DateFormat('MMM dd, yyyy').format(value!)
                  : hint,
              style: TextStyle(
                color: value != null ? Colors.black : Colors.grey,
              ),
            ),
            const Icon(Icons.calendar_today),
          ],
        ),
      ),
    );
  }
}

class _TimePickerField extends StatelessWidget {
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;

  const _TimePickerField({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final time = await showTimePicker(
          context: context,
          initialTime: value,
        );
        if (time != null) onChanged(time);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(value.format(context)),
            const Icon(Icons.access_time),
          ],
        ),
      ),
    );
  }
}
