import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';
import 'pin_lock_screen.dart';

class NoteEditorScreen extends StatefulWidget {
  final Note? note;

  const NoteEditorScreen({super.key, this.note});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late TextEditingController titleController;
  late TextEditingController contentController;

  bool isFavorite = false;
  bool isPrivate = false;

  final settingsBox = Hive.box('settingsBox');

  @override
  void initState() {
    super.initState();

    titleController = TextEditingController(text: widget.note?.title ?? "");
    contentController = TextEditingController(text: widget.note?.content ?? "");

    isFavorite = widget.note?.isFavorite ?? false;
    isPrivate = widget.note?.isPrivate ?? false;
  }

  // Toggle favorite
  void toggleFavorite() {
    setState(() {
      isFavorite = !isFavorite;
    });
  }

  // Toggle private with PIN verification/registration
  Future<void> togglePrivate() async {
    if (!isPrivate) {
      // Trying to lock the note
      bool authorized = false;

      if (settingsBox.get('pin') == null) {
        // No PIN → register new PIN
        authorized = await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const PinLockScreen(isRegistration: true)),
            ) ??
            false;
      } else {
        // Verify existing PIN
        authorized = await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PinLockScreen()),
            ) ??
            false;
      }

      if (authorized) {
        setState(() {
          isPrivate = true;
        });
      }
    } else {
      // Unlocking private note → require PIN verification
      final verified = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PinLockScreen()),
          ) ??
          false;

      if (verified) {
        setState(() {
          isPrivate = false;
        });
      }
    }
  }

  void saveNote() {
    final notesBox = Hive.box<Note>('notesBox');

    if (widget.note == null) {
      notesBox.add(
        Note(
          title: titleController.text,
          content: contentController.text,
          createdDate: DateTime.now(),
          isFavorite: isFavorite,
          isPrivate: isPrivate,
        ),
      );
    } else {
      widget.note!
        ..title = titleController.text
        ..content = contentController.text
        ..isFavorite = isFavorite
        ..isPrivate = isPrivate
        ..save();
    }

    Navigator.pop(context);
  }

  void deleteNote() {
    if (widget.note != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Delete Note"),
          content: const Text("Are you sure you want to delete this note?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () {
                widget.note!.delete();
                Navigator.pop(context); // close dialog
                Navigator.pop(context); // go back to HomeScreen
              },
              child: const Text("Delete"),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Edit Note"),
        actions: [
          // Favorite toggle
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.white,
            ),
            onPressed: toggleFavorite,
          ),

          // Private toggle with PIN
          IconButton(
            icon: Icon(
              isPrivate ? Icons.lock : Icons.lock_open,
              color: isPrivate ? Colors.yellow : Colors.white,
            ),
            onPressed: togglePrivate,
          ),

          // Save note
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: saveNote,
          ),

          // Delete note
          if (widget.note != null)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: deleteNote,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                hintText: "Title",
                border: InputBorder.none,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: TextField(
                controller: contentController,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: "Start typing...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
