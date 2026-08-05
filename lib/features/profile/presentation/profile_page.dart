import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/l10n_extension.dart';

/// Placeholder Profile tab — no auth/data yet.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          context.l10n.navProfile,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
