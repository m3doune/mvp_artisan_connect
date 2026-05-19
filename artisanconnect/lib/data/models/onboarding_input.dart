import '../../core/utils/validators.dart';
import '../../domain/entities/user_role.dart';

/// Data class for onboarding form input.
class OnboardingInput {
  final String phone;
  final String firstName;
  final String lastName;
  final UserRole role;

  const OnboardingInput({
    required this.phone,
    required this.firstName,
    required this.lastName,
    this.role = UserRole.customer,
  });

  /// Validate all fields. Returns list of error strings (empty if valid).
  List<String> validate() {
    final errors = <String>[];

    final phoneError = validatePhone(phone);
    if (phoneError != null) errors.add(phoneError);

    final firstNameError = validateName(firstName);
    if (firstNameError != null) errors.add(firstNameError);

    final lastNameError = validateName(lastName);
    if (lastNameError != null) errors.add(lastNameError);

    return errors;
  }

  bool get isValid => validate().isEmpty;
}
