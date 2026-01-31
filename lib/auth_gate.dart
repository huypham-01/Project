import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/routes/route_names.dart';
import 'presentation/providers/auth_provider.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    auth.syncAuthState();

    return Navigator(
      initialRoute: auth.isAuthenticated ? RouteNames.home : RouteNames.login,
      onGenerateRoute: AppRouter.generateRoute,
    );
  }
}

