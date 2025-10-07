import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class UploadedFile {
  final String name;
  final String path;
  const UploadedFile({required this.name, required this.path});
}

class SignUpScreen extends StatefulWidget {
  final String role;
  const SignUpScreen({super.key, required this.role});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  bool _isPasswordVisible = false;
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  UploadedFile? _profileImage;
  UploadedFile? _degreeDocument;

  final List<Map<String, dynamic>> _formSteps = [];
  int _currentStep = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _initializeFormSteps();
    _animationController.forward();
  }

  void _initializeFormSteps() {
    _formSteps.addAll([
      {
        'title': 'Personal Information',
        'fields': ['name', 'number', if (widget.role == 'patient') 'email'],
      },
      if (widget.role == 'doctor' || widget.role == 'pharmacist')
        {
          'title': 'Professional Details',
          'fields': [
            'profileImage',
            'address',
            if (widget.role == 'doctor') 'nmrUid',
            if (widget.role == 'doctor') 'degree',
          ],
        },
      {
        'title': 'Security',
        'fields': ['password'],
      },
    ]);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    setState(() {
      _profileImage = const UploadedFile(
        name: 'profile_image.jpg',
        path: '/fake/path/to/profile_image.jpg',
      );
    });
    _showSuccessSnackBar('Profile image uploaded successfully');
  }

  Future<void> _pickDegreeDocument() async {
    setState(() {
      _degreeDocument = const UploadedFile(
        name: 'medical_degree.pdf',
        path: '/fake/path/to/degree.pdf',
      );
    });
    _showSuccessSnackBar('Degree document uploaded successfully');
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Map<String, dynamic> _getRoleConfig() {
    switch (widget.role) {
      case 'doctor':
        return {
          'title': 'Join as Doctor',
          'subtitle':
              'Provide medical consultations and help patients remotely',
          'icon': Icons.medical_services_rounded,
          'color': Color(0xFF2196F3),
          'gradient': LinearGradient(
            colors: [Color(0xFF2196F3), Color(0xFF21CBF3)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        };
      case 'pharmacist':
        return {
          'title': 'Join as Pharmacist',
          'subtitle':
              'Manage medicine availability and assist with prescriptions',
          'icon': Icons.local_pharmacy_rounded,
          'color': Color(0xFFFF9800),
          'gradient': LinearGradient(
            colors: [Color(0xFFFF9800), Color(0xFFFFB74D)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        };
      case 'patient':
      default:
        return {
          'title': 'Join as Patient',
          'subtitle': 'Get immediate medical advice from qualified doctors',
          'icon': Icons.health_and_safety_rounded,
          'color': Color(0xFF4CAF50),
          'gradient': LinearGradient(
            colors: [Color(0xFF4CAF50), Color(0xFF81C784)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        };
    }
  }

  void _nextStep() {
    if (_currentStep < _formSteps.length - 1) {
      setState(() {
        _currentStep++;
        _animationController.reset();
        _animationController.forward();
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
        _animationController.reset();
        _animationController.forward();
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      // Simulate API call
      await Future.delayed(const Duration(seconds: 2));

      setState(() => _isLoading = false);

      // Show success dialog
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 64),
              SizedBox(height: 16),
              Text(
                'Registration Successful!',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Your account is being verified. You will be notified once approved.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600]),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.push('/login/${widget.role}'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _getRoleConfig()['color'],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  minimumSize: Size(200, 50),
                ),
                child: Text(
                  'Continue to Login',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = _getRoleConfig();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header with gradient
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: config['gradient'],
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Step ${_currentStep + 1} of ${_formSteps.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          config['icon'],
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              config['title'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              config['subtitle'],
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Progress indicator
                  LinearProgressIndicator(
                    value: (_currentStep + 1) / _formSteps.length,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ],
              ),
            ),

            // Form content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          _formSteps[_currentStep]['title'],
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please provide your ${_formSteps[_currentStep]['title'].toLowerCase()}',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Dynamic form fields
                        Expanded(
                          child: ListView(children: _buildCurrentStepFields()),
                        ),

                        // Navigation buttons
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            if (_currentStep > 0)
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _previousStep,
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Back'),
                                ),
                              ),
                            if (_currentStep > 0) const SizedBox(width: 12),
                            Expanded(
                              flex: _currentStep > 0 ? 1 : 2,
                              child: ElevatedButton(
                                onPressed: _currentStep < _formSteps.length - 1
                                    ? _nextStep
                                    : _submitForm,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: config['color'],
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                ),
                                child: _isLoading
                                    ? SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor: AlwaysStoppedAnimation(
                                            Colors.white,
                                          ),
                                        ),
                                      )
                                    : Text(
                                        _currentStep < _formSteps.length - 1
                                            ? 'Continue'
                                            : 'Create Account',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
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
          ],
        ),
      ),
    );
  }

  List<Widget> _buildCurrentStepFields() {
    final fields = _formSteps[_currentStep]['fields'] as List<String>;
    final List<Widget> widgets = [];

    for (final field in fields) {
      switch (field) {
        case 'name':
          widgets.add(_buildNameField());
          break;
        case 'number':
          widgets.add(_buildNumberField());
          break;
        case 'email':
          widgets.add(_buildEmailField());
          break;
        case 'profileImage':
          widgets.add(_buildImagePicker());
          break;
        case 'address':
          widgets.add(_buildAddressField());
          break;
        case 'nmrUid':
          widgets.add(_buildNmrUidField());
          break;
        case 'degree':
          widgets.add(_buildFilePicker());
          break;
        case 'password':
          widgets.add(_buildPasswordField());
          break;
      }
      widgets.add(const SizedBox(height: 20));
    }

    return widgets;
  }

  Widget _buildNameField() => TextFormField(
    decoration: InputDecoration(
      labelText: 'Full Name',
      prefixIcon: Icon(Icons.person_outline, color: Colors.grey[600]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _getRoleConfig()['color'], width: 2),
      ),
    ),
    validator: (v) => v!.isEmpty ? 'Please enter your name' : null,
  );

  Widget _buildNumberField() => TextFormField(
    decoration: InputDecoration(
      labelText: 'Mobile Number',
      prefixIcon: Icon(Icons.phone_android_outlined, color: Colors.grey[600]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _getRoleConfig()['color'], width: 2),
      ),
    ),
    keyboardType: TextInputType.phone,
    validator: (v) => v!.length < 10 ? 'Enter a valid 10-digit number' : null,
  );

  Widget _buildEmailField() => TextFormField(
    decoration: InputDecoration(
      labelText: 'Email Address (Optional)',
      prefixIcon: Icon(Icons.email_outlined, color: Colors.grey[600]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _getRoleConfig()['color'], width: 2),
      ),
    ),
    keyboardType: TextInputType.emailAddress,
  );

  Widget _buildAddressField() => TextFormField(
    decoration: InputDecoration(
      labelText: widget.role == 'pharmacist' ? 'Pharmacy Location' : 'Address',
      prefixIcon: Icon(Icons.location_on_outlined, color: Colors.grey[600]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _getRoleConfig()['color'], width: 2),
      ),
    ),
    maxLines: 2,
    validator: (v) => v!.isEmpty ? 'Please enter an address' : null,
  );

  Widget _buildNmrUidField() => TextFormField(
    decoration: InputDecoration(
      labelText: 'National Medical Registry UID',
      prefixIcon: Icon(Icons.badge_outlined, color: Colors.grey[600]),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _getRoleConfig()['color'], width: 2),
      ),
    ),
    validator: (v) => v!.isEmpty ? 'Please enter your NMR UID' : null,
  );

  Widget _buildPasswordField() => TextFormField(
    obscureText: !_isPasswordVisible,
    decoration: InputDecoration(
      labelText: 'Password',
      prefixIcon: Icon(Icons.lock_outline_rounded, color: Colors.grey[600]),
      suffixIcon: IconButton(
        icon: Icon(
          _isPasswordVisible ? Icons.visibility_off : Icons.visibility,
          color: Colors.grey[600],
        ),
        onPressed: () =>
            setState(() => _isPasswordVisible = !_isPasswordVisible),
      ),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: _getRoleConfig()['color'], width: 2),
      ),
    ),
    validator: (v) =>
        v!.length < 6 ? 'Password must be at least 6 characters' : null,
  );

  Widget _buildImagePicker() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Profile Image',
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: Colors.grey[700],
          fontSize: 14,
        ),
      ),
      const SizedBox(height: 8),
      InkWell(
        onTap: _pickProfileImage,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[50],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getRoleConfig()['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  color: _getRoleConfig()['color'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _profileImage?.name ?? 'Upload Profile Image',
                      style: TextStyle(
                        color: _profileImage != null
                            ? Colors.black
                            : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'JPEG, PNG (Max 5MB)',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.upload_file_rounded, color: Colors.grey[500]),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _buildFilePicker() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Medical Degree Certificate',
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: Colors.grey[700],
          fontSize: 14,
        ),
      ),
      const SizedBox(height: 8),
      InkWell(
        onTap: _pickDegreeDocument,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey[50],
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: _getRoleConfig()['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.description_outlined,
                  color: _getRoleConfig()['color'],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _degreeDocument?.name ?? 'Upload Degree Document',
                      style: TextStyle(
                        color: _degreeDocument != null
                            ? Colors.black
                            : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'PDF, DOC (Max 10MB)',
                      style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.upload_file_rounded, color: Colors.grey[500]),
            ],
          ),
        ),
      ),
    ],
  );
}
