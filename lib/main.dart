import 'package:flutter/material.dart';
import 'package:parts_work/data/repository.dart';
import 'package:parts_work/screens/home_screen.dart';
import 'package:parts_work/theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(PartsWorkApp(repository: ConversationRepository()));
}

class PartsWorkApp extends StatelessWidget {
  const PartsWorkApp({super.key, required this.repository});

  final ConversationRepository repository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Parts Work',
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      home: HomeScreen(repository: repository),
    );
  }
}
