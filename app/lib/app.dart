import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'screens/products_screen.dart';

class MainApp extends StatelessWidget {
  const MainApp({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: userId == null
          ? const LoginScreen()
          : ProductsScreen(userId: userId),
    );
  }
}
