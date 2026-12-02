import 'package:uuid/uuid.dart';

const uuid = Uuid();

class SubTask {
  final String id;
  final String title;
  final bool isDone;

  SubTask({required this.title, required this.isDone}) : id = uuid.v4();

  SubTask._({required this.id, required this.title, required this.isDone});

  SubTask copyWith({String? title, bool? isDone}) {
    return SubTask._(
      id: id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }
}
