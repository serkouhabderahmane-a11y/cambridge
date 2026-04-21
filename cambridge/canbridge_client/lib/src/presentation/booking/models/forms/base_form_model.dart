abstract class BaseFormModel {
  Map<String, String> get errors;
  bool get isValid;
  void clearErrors();
  Map<String, dynamic> toJson();
}

class FormValidationResult {
  final bool isValid;
  final Map<String, String> errors;

  FormValidationResult({
    required this.isValid,
    this.errors = const {},
  });

  factory FormValidationResult.valid() =>
      FormValidationResult(isValid: true);

  factory FormValidationResult.invalid(Map<String, String> errors) =>
      FormValidationResult(isValid: false, errors: errors);
}
