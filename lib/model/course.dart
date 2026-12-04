import 'package:uuid/uuid.dart';

const _uuid = Uuid();

class Course {
  final String id;
  final String name;

  Course({required this.name}) : id = _uuid.v4() {
    if (name.trim().isEmpty) {
      throw ArgumentError('Course name cannot be empty');
    }
  }

  Course._({required this.id, required this.name}) {
    if (name.trim().isEmpty) {
      throw ArgumentError('Course name cannot be empty');
    }
  }

  /// Returns a copy with updated fields while preserving `id`.
  Course copyWith({String? name}) {
    return Course._(id: id, name: name ?? this.name);
  }
}
