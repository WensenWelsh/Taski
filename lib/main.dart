import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/opening_screen.dart';
import 'screens/auth/register_screen.dart';

void main() {
  runApp(const TaskiApp());
}

class TaskiApp extends StatelessWidget {
  const TaskiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Taski',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const OpeningScreen(),
      routes: <String, WidgetBuilder>{
        OpeningScreen.routeName: (_) => const OpeningScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
      },
    );
  }
}
