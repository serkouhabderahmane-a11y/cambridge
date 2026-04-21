import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/booking_controller.dart';
import '../models/booking_step.dart';
import '../views/service_selection_screen.dart';
import '../views/booking_forms_screen.dart';
import '../views/review_screen.dart';
import '../views/success_screen.dart';

class BookingFlowManager extends StatefulWidget {
  final int? orderId;
  final int? initialStep;

  const BookingFlowManager({
    super.key,
    this.orderId,
    this.initialStep,
  });

  @override
  State<BookingFlowManager> createState() => _BookingFlowManagerState();
}

class _BookingFlowManagerState extends State<BookingFlowManager> {
  late BookingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<BookingController>();
    
    if (widget.orderId != null) {
      _controller.setOrderId(widget.orderId!);
    }
    
    if (widget.initialStep != null) {
      _controller.goToStep(BookingStep.values[widget.initialStep!]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _handleBack();
        }
      },
      child: Scaffold(
        body: Obx(() => _buildScreen()),
      ),
    );
  }

  Widget _buildScreen() {
    final step = _controller.currentStep.value;
    _log('Building screen for step: ${step.displayName}');

    switch (step) {
      case BookingStep.initial:
        _controller.startBookingFlow();
        return const _LoadingScreen();

      case BookingStep.selectingServices:
        return ServiceSelectionScreen(controller: _controller);

      case BookingStep.fillingForms:
        return BookingFormsScreen(controller: _controller);

      case BookingStep.reviewing:
        return ReviewScreen(controller: _controller);

      case BookingStep.submitting:
        return const _SubmittingScreen();

      case BookingStep.success:
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _controller.navigateToSuccess();
        });
        return const SuccessScreen();

      case BookingStep.error:
        return _ErrorScreen(
          message: _controller.errorMessage.value,
          onRetry: () => _controller.retryBooking(),
          onBack: () => _controller.goToPreviousStep(),
        );
    }
  }

  void _handleBack() {
    _log('Handling back navigation');
    
    if (_controller.currentStep.value == BookingStep.submitting ||
        _controller.currentStep.value == BookingStep.success) {
      return;
    }

    if (_controller.currentStep.value == BookingStep.initial) {
      Navigator.of(context).pop();
      return;
    }

    final success = _controller.goToPreviousStep();
    if (!success && mounted) {
      _showExitConfirmation();
    }
  }

  void _showExitConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Booking?'),
        content: const Text(
          'Are you sure you want to cancel your booking? '
          'All entered data will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Booking'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _controller.resetBooking();
              Navigator.of(context).pop();
            },
            child: const Text('Cancel Booking'),
          ),
        ],
      ),
    );
  }

  void _log(String message) {
    debugPrint('[BookingFlowManager] $message');
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }
}

class _SubmittingScreen extends StatelessWidget {
  const _SubmittingScreen();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 24),
          Text(
            'Submitting your booking...',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text('Please wait'),
        ],
      ),
    );
  }
}

class _ErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  const _ErrorScreen({
    required this.message,
    required this.onRetry,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Booking Failed',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onBack,
              child: const Text('Go Back'),
            ),
          ],
        ),
      ),
    );
  }
}
