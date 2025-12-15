import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'models/note.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();
  Hive.registerAdapter(NoteAdapter());

  // Open Hive boxes
  await Hive.openBox<Note>('notesBox');
  await Hive.openBox('settingsBox'); // For PIN storage
  await Hive.openBox('userBox'); // For login info

  final userBox = Hive.box('userBox');

  runApp(NotePadApp(isLoggedIn: userBox.get('loggedIn') ?? false));
}

class NotePadApp extends StatelessWidget {
  final bool isLoggedIn;
  const NotePadApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mobile NotePad App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false,
      home: isLoggedIn ? const HomeScreen() : const LoginScreen(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/home': (context) => const HomeScreen(),
      },
    );
  }
}
