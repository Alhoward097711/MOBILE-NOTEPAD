import 'package:hive/hive.dart';
part 'note.g.dart';

@HiveType(typeId: 0)
class Note extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  String content;

  @HiveField(2)
  DateTime createdDate;

  @HiveField(3)
  bool isFavorite;

  @HiveField(4)
  bool isPrivate;

  Note({
    required this.title,
    required this.content,
    required this.createdDate,
    this.isFavorite = false,
    this.isPrivate = false,
  });
}
