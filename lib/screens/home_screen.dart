import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/note.dart';
import 'note_editor_screen.dart';
import 'pin_lock_screen.dart';

enum FavoriteSortOption { date, title }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final Box<Note> notesBox = Hive.box<Note>('notesBox');
  bool privateTabUnlocked = false;
  FavoriteSortOption favoriteSortOption = FavoriteSortOption.date;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);

    _tabController.addListener(() async {
      if (_tabController.index == 1 && !privateTabUnlocked) {
        final settingsBox = Hive.box('settingsBox');
        if (settingsBox.get('pin') != null) {
          bool unlocked = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const PinLockScreen()),
          );
          if (unlocked != true) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Incorrect PIN!")),
            );
            _tabController.index = 0;
            return;
          }
        }
        privateTabUnlocked = true;
      }
    });
  }

  Future<void> openNote(Note note) async {
    if (note.isPrivate) {
      final settingsBox = Hive.box('settingsBox');
      if (settingsBox.get('pin') != null) {
        bool unlocked = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PinLockScreen()),
        );
        if (unlocked != true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Incorrect PIN!")),
          );
          return;
        }
      }
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => NoteEditorScreen(note: note)),
    );
  }

  void deleteNote(Note note) {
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
              note.delete();
              Navigator.pop(context);
            },
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Notes"),
        actions: [
          // Logout
          IconButton(
            icon: Image.asset(
              "assets/icons/logout.png",
              width: 24,
              height: 24,
            ),
            onPressed: () {
              final userBox = Hive.box('userBox');
              userBox.put('loggedIn', false);
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),

          // Sort (Favorites Tab only)
          if (_tabController.index == 2)
            PopupMenuButton<FavoriteSortOption>(
              icon: Image.asset(
                "assets/icons/backicon.png",
                width: 24,
                height: 24,
              ),
              onSelected: (value) {
                setState(() {
                  favoriteSortOption = value;
                });
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: FavoriteSortOption.date,
                  child: Text("Sort by Date"),
                ),
                const PopupMenuItem(
                  value: FavoriteSortOption.title,
                  child: Text("Sort by Title"),
                ),
              ],
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Public Notes'),
            Tab(text: 'Private Notes'),
            Tab(text: 'Favorites'),
          ],
        ),
      ),

      body: ValueListenableBuilder(
        valueListenable: notesBox.listenable(),
        builder: (context, Box<Note> box, _) {
          final publicNotes = box.values.where((n) => !n.isPrivate).toList();
          final privateNotes = box.values.where((n) => n.isPrivate).toList();
          var favoriteNotes = box.values.where((n) => n.isFavorite).toList();

          if (favoriteSortOption == FavoriteSortOption.date) {
            favoriteNotes.sort((a, b) => b.createdDate.compareTo(a.createdDate));
          } else if (favoriteSortOption == FavoriteSortOption.title) {
            favoriteNotes.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
          }

          return TabBarView(
            controller: _tabController,
            children: [
              // Public Notes
              publicNotes.isEmpty
                  ? const Center(child: Text("No public notes yet."))
                  : ListView.builder(
                      itemCount: publicNotes.length,
                      itemBuilder: (context, index) {
                        final note = publicNotes[index];
                        return ListTile(
                          title: Text(note.title),
                          subtitle: Text(
                            note.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => openNote(note),
                          trailing: IconButton(
                            icon: Image.asset(
                              "assets/icons/delete.png",
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () => deleteNote(note),
                          ),
                        );
                      },
                    ),

              // Private Notes
              privateNotes.isEmpty
                  ? const Center(child: Text("No private notes yet."))
                  : ListView.builder(
                      itemCount: privateNotes.length,
                      itemBuilder: (context, index) {
                        final note = privateNotes[index];
                        return ListTile(
                          title: Text(note.title),
                          subtitle: Text(
                            note.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => openNote(note),
                          trailing: IconButton(
                            icon: Image.asset(
                              "assets/icons/delete.png",
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () => deleteNote(note),
                          ),
                        );
                      },
                    ),

              // Favorites
              favoriteNotes.isEmpty
                  ? const Center(child: Text("No favorite notes yet."))
                  : ListView.builder(
                      itemCount: favoriteNotes.length,
                      itemBuilder: (context, index) {
                        final note = favoriteNotes[index];
                        return ListTile(
                          title: Text(note.title),
                          subtitle: Text(
                            note.content,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => openNote(note),
                          trailing: IconButton(
                            icon: Image.asset(
                              "assets/icons/delete.png",
                              width: 24,
                              height: 24,
                            ),
                            onPressed: () => deleteNote(note),
                          ),
                        );
                      },
                    ),
            ],
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NoteEditorScreen()),
          );
        },
        child: Image.asset(
          "assets/icons/add.png",
          width: 28,
          height: 28,
        ),
      ),
    );
  }
}
