class TeacherProfileValidator {
  static String? validateName(String? name) {
    if (name == null || name.trim().isEmpty) {
      return 'Name is required';
    }

    if (name.trim().length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  static String? validatePhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) {
      return 'Phone number is required';
    }

    if (phone.trim().length < 10) {
      return 'Phone number must be at least 10 digits';
    }

    return null;
  }

  static String? validateExperience(String? experience) {
    if (experience == null || experience.trim().isEmpty) {
      return 'Experience is required';
    }

    final years = int.tryParse(experience.trim());

    if (years == null || years < 0) {
      return 'Enter a valid experience';
    }

    if (years > 50) {
      return 'Experience cannot exceed 50 years';
    }

    return null;
  }

  static String? validateBio(String? bio) {
    if (bio == null || bio.trim().isEmpty) {
      return 'Bio is required';
    }

    if (bio.trim().length < 10) {
      return 'Bio must be at least 10 characters';
    }

    return null;
  }
}