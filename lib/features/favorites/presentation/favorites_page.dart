import 'package:flutter/material.dart';
import 'package:paga_aqui/extensions/l10n_extension.dart';

/// Placeholder Favorites tab — no data yet.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          context.l10n.navFavorites,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
      ),
    );
  }
}
