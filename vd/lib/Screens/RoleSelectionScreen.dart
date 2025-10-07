import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:vd/core/router.dart';

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.medical_services_outlined,
                  size: 60,
                  color: Color(0xFF007BFF),
                ),
                const SizedBox(height: 20),
                Text(
                  'Welcome to MediConnect',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displayLarge,
                ),
                const SizedBox(height: 12),
                Text(
                  'Please select your role to continue.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 48),
                _RoleCard(
                  icon: Icons.personal_injury_rounded,
                  title: 'Patient',
                  description:
                      'Access medical consultations and manage your health.',
                  onTap: () => context.push(
                    AppRouter.loginRoute.replaceFirst(':role', 'patient'),
                  ),
                ),
                const SizedBox(height: 20),
                _RoleCard(
                  icon: Icons.medical_information_rounded,
                  title: 'Doctor',
                  description:
                      'Provide consultations and manage patient appointments.',
                  onTap: () => context.push(
                    AppRouter.loginRoute.replaceFirst(':role', 'doctor'),
                  ),
                ),
                const SizedBox(height: 20),
                _RoleCard(
                  icon: Icons.local_pharmacy_rounded,
                  title: 'Pharmacist',
                  description:
                      'Manage prescriptions and check medicine availability.',
                  onTap: () => context.push(
                    AppRouter.loginRoute.replaceFirst(':role', 'pharmacist'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  const _RoleCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      shadowColor: theme.colorScheme.primary.withOpacity(0.1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Row(
            children: [
              Icon(icon, size: 40, color: theme.colorScheme.primary),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(description, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.grey.shade400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
