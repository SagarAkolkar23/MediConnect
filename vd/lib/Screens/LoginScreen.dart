import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  final String role;
  const LoginScreen({super.key, required this.role});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;

  Map<String, dynamic> _getRoleConfig() {
    switch (widget.role) {
      case 'doctor':
        return {
          'title': 'Doctor Login',
          'icon': Icons.medical_services_outlined,
          'fields': ['email', 'password', 'license'],
          'color': Colors.teal,
        };
      case 'pharmacist':
        return {
          'title': 'Pharmacist Login',
          'icon': Icons.local_pharmacy_outlined,
          'fields': ['email', 'password', 'registration'],
          'color': Colors.green,
        };
      case 'patient':
      default:
        return {
          'title': 'Patient Login',
          'icon': Icons.personal_injury_outlined,
          'fields': ['phone', 'password'],
          'color': const Color(0xFF007BFF),
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = _getRoleConfig();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => context.pop(),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.black87,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          // ✅ UI Improvement: Constrain width for a better look on large screens
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(config['icon'], size: 50, color: config['color']),
                  const SizedBox(height: 20),
                  Text(
                    config['title'],
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Welcome back! Please sign in.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Dynamically build form fields
                  if (config['fields'].contains('email')) _buildEmailField(),
                  if (config['fields'].contains('phone')) _buildPhoneField(),
                  const SizedBox(height: 16),
                  if (config['fields'].contains('password'))
                    _buildPasswordField(),
                  const SizedBox(height: 16),
                  if (config['fields'].contains('license'))
                    _buildLicenseField('Medical License ID'),
                  if (config['fields'].contains('registration'))
                    _buildLicenseField('Pharmacy Registration No.'),

                  // Forgot Password Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        /* Forgot password logic */
                      },
                      child: Text(
                        'Forgot Password?',
                        style: TextStyle(color: config['color']),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Login Button
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: config['color'],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Logging in as ${widget.role}...'),
                          ),
                        );
                      }
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // ✅ FEATURE: Navigate to Sign Up Screen
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account?",
                        style: theme.textTheme.bodyMedium,
                      ),
                      TextButton(
                        onPressed: () {
                          // Navigate to the sign-up screen for the current role
                          context.push('/signup/${widget.role}');
                        },
                        child: Text(
                          'Sign Up',
                          style: TextStyle(
                            color: config['color'],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Reusable Form Field Widgets with improved UI ---

  Widget _buildEmailField() {
    return TextFormField(
      decoration: const InputDecoration(
        labelText: 'Email Address',
        prefixIcon: Icon(Icons.email_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (v) =>
          (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      decoration: const InputDecoration(
        labelText: 'Mobile Number',
        prefixIcon: Icon(Icons.phone_android_outlined),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      keyboardType: TextInputType.phone,
      validator: (v) =>
          (v == null || v.length < 10) ? 'Please enter a valid number' : null,
    );
  }

  Widget _buildPasswordField() {
    return TextFormField(
      obscureText: !_isPasswordVisible,
      decoration: InputDecoration(
        labelText: 'Password',
        prefixIcon: const Icon(Icons.lock_outline_rounded),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
        suffixIcon: IconButton(
          icon: Icon(
            _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
          ),
          onPressed: () =>
              setState(() => _isPasswordVisible = !_isPasswordVisible),
        ),
      ),
      validator: (v) => (v == null || v.length < 6)
          ? 'Password must be at least 6 characters'
          : null,
    );
  }

  Widget _buildLicenseField(String label) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.badge_outlined),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      validator: (v) =>
          (v == null || v.isEmpty) ? 'This field cannot be empty' : null,
    );
  }
}
