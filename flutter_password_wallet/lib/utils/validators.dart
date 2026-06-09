class PasswordValidators {
  /// Validates master password
  static (bool, String?) validateMasterPassword(String password) {
    if (password.isEmpty) {
      return (false, 'Master password is required');
    }

    if (password.length < 8) {
      return (false, 'Master password must be at least 8 characters');
    }

    if (password.length > 128) {
      return (false, 'Master password must not exceed 128 characters');
    }

    return (true, null);
  }

  /// Validates website/service name
  static (bool, String?) validateWebsite(String website) {
    if (website.trim().isEmpty) {
      return (false, 'Website/service name is required');
    }

    if (website.length > 255) {
      return (false, 'Website name must not exceed 255 characters');
    }

    return (true, null);
  }

  /// Validates username
  static (bool, String?) validateUsername(String username) {
    if (username.trim().isEmpty) {
      return (false, 'Username/email is required');
    }

    if (username.length > 255) {
      return (false, 'Username must not exceed 255 characters');
    }

    return (true, null);
  }

  /// Validates password
  static (bool, String?) validatePassword(String password) {
    if (password.isEmpty) {
      return (false, 'Password is required');
    }

    if (password.length > 512) {
      return (false, 'Password must not exceed 512 characters');
    }

    return (true, null);
  }

  /// Validates notes field
  static (bool, String?) validateNotes(String? notes) {
    if (notes == null) {
      return (true, null);
    }

    if (notes.length > 2048) {
      return (false, 'Notes must not exceed 2048 characters');
    }

    return (true, null);
  }

  /// Checks if email is valid
  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Checks if URL is valid
  static bool isValidUrl(String url) {
    final urlRegex = RegExp(
      r'^(https?:\/\/)?([\da-z\.-]+)\.([a-z\.]{2,6})(\/[\/\w \.-]*)*\/?$',
    );
    return urlRegex.hasMatch(url);
  }
}
