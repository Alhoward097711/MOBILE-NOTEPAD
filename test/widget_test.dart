import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:mobile_notepad_app/main.dart';
import 'package:mobile_notepad_app/models/note.dart';

void main() async {
  // Initialize Hive for testing
  TestWidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  Hive.registerAdapter(NoteAdapter());

  // Open boxes
  await Hive.openBox<Note>('notesBox');
  await Hive.openBox('settingsBox');
  await Hive.openBox('userBox');

  testWidgets('Full app flow test', (WidgetTester tester) async {
    await tester.pumpWidget(const NotePadApp(isLoggedIn: false));

    // -------- Login / Sign Up --------
    expect(find.text('Login'), findsOneWidget);

    // Switch to Sign Up
    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pumpAndSettle();

    expect(find.text('Sign Up'), findsOneWidget);

    // Enter username and password
    await tester.enterText(find.byType(TextField).at(0), 'testuser');
    await tester.enterText(find.byType(TextField).at(1), '1234');

    // Tap Sign Up
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    // Should navigate to HomeScreen
    expect(find.text('My Notes'), findsOneWidget);

    // -------- Create a new note --------
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();

    expect(find.text('Start writing your note...'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), 'Test Note');
    await tester.enterText(find.byType(TextField).at(1), 'This is a test note.');

    // Save note
    await tester.tap(find.byIcon(Icons.save));
    await tester.pumpAndSettle();

    // -------- Verify note appears in Public Notes --------
    expect(find.text('Test Note'), findsOneWidget);

    // -------- Mark note as Favorite --------
    await tester.tap(find.text('Test Note'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();

    // Go back
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Switch to Favorites tab
    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Test Note'), findsOneWidget);

    // -------- Mark note as Private (should trigger PIN setup) --------
    await tester.tap(find.text('Test Note'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.lock_open));
    await tester.pumpAndSettle();

    // Set PIN
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Set PIN'));
    await tester.pumpAndSettle();

    // Verify note is now private
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Private Notes'));
    await tester.pumpAndSettle();

    // Unlock with PIN
    await tester.enterText(find.byType(TextField), '1234');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Test Note'), findsOneWidget);

    // -------- Logout --------
    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
  });
}
