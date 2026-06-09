import 'dart:math';

class PasswordGeneratorService {
  static const String _uppercase = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String _lowercase = 'abcdefghijklmnopqrstuvwxyz';
  static const String _digits = '0123456789';
  static const String _specialChars = '!@#\$%^&*()_+-=[]{}|;:,.<>?';

  final Random _random = Random.secure();

  /// Generates a random password with specified criteria
  String generatePassword({
    int length = 16,
    bool useUppercase = true,
    bool useLowercase = true,
    bool useDigits = true,
    bool useSpecialChars = true,
  }) {
    if (length < 4) throw ArgumentError('Password length must be at least 4');

    String chars = '';
    if (useUppercase) chars += _uppercase;
    if (useLowercase) chars += _lowercase;
    if (useDigits) chars += _digits;
    if (useSpecialChars) chars += _specialChars;

    if (chars.isEmpty) {
      throw ArgumentError('At least one character set must be selected');
    }

    // Ensure at least one character from each selected set
    final password = <String>[];
    
    if (useUppercase) {
      password.add(_uppercase[_random.nextInt(_uppercase.length)]);
    }
    if (useLowercase) {
      password.add(_lowercase[_random.nextInt(_lowercase.length)]);
    }
    if (useDigits) {
      password.add(_digits[_random.nextInt(_digits.length)]);
    }
    if (useSpecialChars) {
      password.add(_specialChars[_random.nextInt(_specialChars.length)]);
    }

    // Fill remaining length with random characters from all selected sets
    while (password.length < length) {
      password.add(chars[_random.nextInt(chars.length)]);
    }

    // Shuffle the password to avoid predictable patterns
    password.shuffle(_random);
    
    return password.join();
  }

  /// Evaluates password strength (0-5)
  int evaluatePasswordStrength(String password) {
    if (password.isEmpty) return 0;
    
    int score = 0;
    
    // Length scoring
    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (password.length >= 16) score++;
    
    // Character variety scoring
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#\$%^&*()_+\-=\[\]{}|;:,.<>?]').hasMatch(password)) score++;
    
    return score.clamp(0, 5);
  }

  /// Gets a human-readable strength label
  String getStrengthLabel(int strength) {
    switch (strength) {
      case 0:
        return 'Very Weak';
      case 1:
        return 'Weak';
      case 2:
        return 'Fair';
      case 3:
        return 'Good';
      case 4:
        return 'Strong';
      case 5:
        return 'Very Strong';
      default:
        return 'Unknown';
    }
  }

  /// Gets color for strength indicator
  String getStrengthColor(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return '#FF6B6B'; // Red
      case 2:
        return '#FFA726'; // Orange
      case 3:
        return '#FFD93D'; // Yellow
      case 4:
      case 5:
        return '#6BCB77'; // Green
      default:
        return '#CCCCCC'; // Gray
    }
  }
}
