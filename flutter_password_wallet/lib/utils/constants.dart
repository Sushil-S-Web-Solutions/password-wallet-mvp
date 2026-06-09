class AppConstants {
  // Master password constraints
  static const int minMasterPasswordLength = 8;
  static const int maxMasterPasswordLength = 128;

  // Password constraints
  static const int minPasswordLength = 1;
  static const int defaultGeneratedPasswordLength = 16;
  static const int maxGeneratedPasswordLength = 64;

  // Session timeout
  static const int defaultSessionTimeoutMinutes = 15;
  static const int minSessionTimeoutMinutes = 1;
  static const int maxSessionTimeoutMinutes = 120;

  // Clipboard timer
  static const int clipboardClearDelaySeconds = 30;

  // Categories
  static const List<String> defaultCategories = [
    'Email',
    'Banking',
    'Social Media',
    'Shopping',
    'Work',
    'Gaming',
    'Other',
  ];

  // Password strength levels
  static const List<String> passwordStrengthLabels = [
    'Very Weak',
    'Weak',
    'Fair',
    'Good',
    'Strong',
    'Very Strong',
  ];

  // Database names
  static const String hiveBoxName = 'passwords';
  static const String settingsBoxName = 'settings';

  // Date format
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateTimeFormat = 'MMM dd, yyyy - HH:mm';

  // Character sets for password generation
  static const String uppercaseLetters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String lowercaseLetters = 'abcdefghijklmnopqrstuvwxyz';
  static const String digits = '0123456789';
  static const String specialCharacters = '!@#\$%^&*()_+-=[]{}|;:,.<>?';
}

class AppDimensions {
  // Padding
  static const double paddingXSmall = 4;
  static const double paddingSmall = 8;
  static const double paddingMedium = 16;
  static const double paddingLarge = 24;
  static const double paddingXLarge = 32;

  // Border radius
  static const double radiusSmall = 4;
  static const double radiusMedium = 8;
  static const double radiusLarge = 12;
  static const double radiusXLarge = 16;

  // Icon sizes
  static const double iconSmall = 16;
  static const double iconMedium = 24;
  static const double iconLarge = 32;
  static const double iconXLarge = 48;

  // Line height
  static const double lineHeightSmall = 1.2;
  static const double lineHeightMedium = 1.5;
  static const double lineHeightLarge = 1.8;
}

class AppErrors {
  static const String masterPasswordNotSet =
      'Master password not set. Please set up your password first.';
  static const String userNotAuthenticated = 'User is not authenticated';
  static const String invalidMasterPassword = 'Invalid master password';
  static const String passwordTooShort = 'Password must be at least 8 characters';
  static const String passwordTooLong = 'Password must not exceed 128 characters';
  static const String websiteRequired = 'Website name is required';
  static const String usernameRequired = 'Username is required';
  static const String passwordRequired = 'Password is required';
  static const String encryptionFailed = 'Failed to encrypt password';
  static const String decryptionFailed = 'Failed to decrypt password';
  static const String saveFailed = 'Failed to save password';
  static const String loadFailed = 'Failed to load passwords';
  static const String deleteFailed = 'Failed to delete password';
  static const String biometricNotAvailable = 'Biometric authentication not available';
  static const String biometricFailed = 'Biometric authentication failed';
}

class AppMessages {
  static const String appName = 'Password Wallet';
  static const String appVersion = '1.0.0';
  static const String welcome = 'Welcome to Password Wallet';
  static const String setupMasterPassword = 'Set Up Master Password';
  static const String enterMasterPassword = 'Enter Your Master Password';
  static const String confirmMasterPassword = 'Confirm Master Password';
  static const String passwordSetSuccessfully = 'Master password set successfully!';
  static const String passwordChangedSuccessfully = 'Master password changed successfully!';
  static const String passwordDeleted = 'Password deleted successfully';
  static const String passwordCopied = 'Password copied to clipboard';
  static const String usernameCopied = 'Username copied to clipboard';
  static const String loggedOut = 'Logged out successfully';
  static const String areYouSure = 'Are you sure?';
  static const String deletePasswordConfirm =
      'Are you sure you want to delete this password? This action cannot be undone.';
  static const String logoutConfirm =
      'Are you sure you want to log out? You will need to enter your master password again.';
}
