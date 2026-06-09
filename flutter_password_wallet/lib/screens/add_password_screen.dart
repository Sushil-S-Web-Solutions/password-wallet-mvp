import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/password_entry.dart';
import '../providers/password_provider.dart';
import '../services/password_generator_service.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class AddPasswordScreen extends ConsumerStatefulWidget {
  final String? passwordId;

  const AddPasswordScreen({Key? key, this.passwordId}) : super(key: key);

  @override
  ConsumerState<AddPasswordScreen> createState() => _AddPasswordScreenState();
}

class _AddPasswordScreenState extends ConsumerState<AddPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _websiteController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _notesController = TextEditingController();

  String? _selectedCategory;
  bool _isPasswordVisible = false;
  int _passwordStrength = 0;
  bool _isLoading = false;

  late PasswordGeneratorService _generatorService;

  @override
  void initState() {
    super.initState();
    _generatorService = PasswordGeneratorService();
    _selectedCategory = AppConstants.defaultCategories.first;
  }

  @override
  void dispose() {
    _websiteController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _updatePasswordStrength() {
    setState(() {
      _passwordStrength =
          _generatorService.evaluatePasswordStrength(_passwordController.text);
    });
  }

  void _generatePassword() {
    final generated = _generatorService.generatePassword();
    setState(() {
      _passwordController.text = generated;
      _updatePasswordStrength();
    });
  }

  Future<void> _savePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final now = DateTime.now();
      final entry = PasswordEntry(
        id: widget.passwordId ?? const Uuid().v4(),
        website: _websiteController.text,
        username: _usernameController.text,
        encryptedPassword: _passwordController.text,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
        category: _selectedCategory,
        tags: [],
        createdAt: now,
        updatedAt: now,
      );

      if (widget.passwordId == null) {
        await ref.read(addPasswordProvider(entry).future);
      } else {
        await ref.read(updatePasswordProvider(entry).future);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.passwordId == null
                  ? 'Password saved successfully'
                  : 'Password updated successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: const Color(0xFFDC2626),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.passwordId == null ? 'Add Password' : 'Edit Password',
        ),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _websiteController,
                  decoration: InputDecoration(
                    labelText: 'Website/Service',
                    hintText: 'e.g., Gmail, Twitter, Bank',
                    prefixIcon: const Icon(Icons.language),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    final (isValid, error) =
                        PasswordValidators.validateWebsite(value ?? '');
                    return error;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _usernameController,
                  decoration: InputDecoration(
                    labelText: 'Username/Email',
                    hintText: 'e.g., user@example.com',
                    prefixIcon: const Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  validator: (value) {
                    final (isValid, error) =
                        PasswordValidators.validateUsername(value ?? '');
                    return error;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordController,
                  obscureText: !_isPasswordVisible,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.refresh),
                          onPressed: _generatePassword,
                        ),
                      ],
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: (_) => _updatePasswordStrength(),
                  validator: (value) {
                    final (isValid, error) =
                        PasswordValidators.validatePassword(value ?? '');
                    return error;
                  },
                ),
                if (_passwordController.text.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _PasswordStrengthIndicator(
                      strength: _passwordStrength,
                      service: _generatorService,
                    ),
                  ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: InputDecoration(
                    labelText: 'Category',
                    prefixIcon: const Icon(Icons.category),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: AppConstants.defaultCategories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedCategory = value);
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: 'Notes (Optional)',
                    hintText: 'Add any notes about this password',
                    prefixIcon: const Icon(Icons.note),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  minLines: 3,
                  maxLines: 5,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isLoading ? null : _savePassword,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : const Text('Save Password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthIndicator extends StatelessWidget {
  final int strength;
  final PasswordGeneratorService service;

  const _PasswordStrengthIndicator({
    required this.strength,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: (strength + 1) / 6,
                  minHeight: 6,
                  backgroundColor: Colors.grey[300],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    _getColor(strength),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              service.getStrengthLabel(strength),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _getColor(strength),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Color _getColor(int strength) {
    switch (strength) {
      case 0:
      case 1:
        return const Color(0xFFEF4444);
      case 2:
        return const Color(0xFFF97316);
      case 3:
        return const Color(0xFFEAB308);
      case 4:
      case 5:
        return const Color(0xFF22C55E);
      default:
        return Colors.grey;
    }
  }
}
