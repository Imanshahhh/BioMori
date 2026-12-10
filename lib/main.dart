import 'package:material_ui/material_ui.dart';
import 'theme.dart';
import 'main_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BioMori',
      theme: buildTheme(),
      home: const MainScreen(),
    );
  }
}