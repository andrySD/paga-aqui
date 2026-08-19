import 'package:flutter/material.dart';

/// Neutral startup gate while the first post-onboarding license decision loads.
class LicenseStartupPage extends StatelessWidget {
  const LicenseStartupPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
