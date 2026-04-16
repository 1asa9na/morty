import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:rickandmorty/features/home/presentation/pages/home_page.dart';

abstract final class AppRoutes {
  static const characters = 'characters';
  static const characterDetails = 'character-details';
}

class AppRouter {
  late final GoRouter router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        name: AppRoutes.characters,
        builder: (context, state) => const HomePage(),
      ),
    ],
    errorBuilder: (context, state) => const _RouteErrorPage(),
  );
}

class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: Text('Route not found')));
  }
}
