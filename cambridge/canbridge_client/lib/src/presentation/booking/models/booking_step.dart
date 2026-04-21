enum BookingStep {
  initial,
  selectingServices,
  fillingForms,
  reviewing,
  submitting,
  success,
  error,
}

extension BookingStepExtension on BookingStep {
  String get displayName {
    switch (this) {
      case BookingStep.initial:
        return 'Start';
      case BookingStep.selectingServices:
        return 'Select Services';
      case BookingStep.fillingForms:
        return 'Fill Details';
      case BookingStep.reviewing:
        return 'Review';
      case BookingStep.submitting:
        return 'Submitting';
      case BookingStep.success:
        return 'Success';
      case BookingStep.error:
        return 'Error';
    }
  }

  bool get canGoBack {
    switch (this) {
      case BookingStep.initial:
        return false;
      case BookingStep.selectingServices:
        return true;
      case BookingStep.fillingForms:
        return true;
      case BookingStep.reviewing:
        return true;
      case BookingStep.submitting:
        return false;
      case BookingStep.success:
        return false;
      case BookingStep.error:
        return false;
    }
  }

  BookingStep? get nextStep {
    switch (this) {
      case BookingStep.initial:
        return BookingStep.selectingServices;
      case BookingStep.selectingServices:
        return BookingStep.fillingForms;
      case BookingStep.fillingForms:
        return BookingStep.reviewing;
      case BookingStep.reviewing:
        return BookingStep.submitting;
      case BookingStep.submitting:
        return BookingStep.success;
      case BookingStep.success:
        return null;
      case BookingStep.error:
        return BookingStep.reviewing;
    }
  }

  BookingStep? get previousStep {
    switch (this) {
      case BookingStep.initial:
        return null;
      case BookingStep.selectingServices:
        return BookingStep.initial;
      case BookingStep.fillingForms:
        return BookingStep.selectingServices;
      case BookingStep.reviewing:
        return BookingStep.fillingForms;
      case BookingStep.submitting:
        return null;
      case BookingStep.success:
        return null;
      case BookingStep.error:
        return BookingStep.reviewing;
    }
  }
}
