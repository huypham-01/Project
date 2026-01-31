import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:todo/presentation/screens/login_screen.dart';
import '../../presentation/providers/auth_provider.dart';

class RouteGuard {
  static Route<dynamic> guardRoute(
    RouteSettings settings,
    WidgetBuilder builder,
  ) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) {
        final auth = context.read<AuthProvider>();

        // ❌ Chưa login → đá về login
        if (!auth.isAuthenticated) {
          return const LoginScreen();
        }

        // ✅ Được phép
        return builder(context);
      },
    );
  }
}
