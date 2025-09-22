import 'package:hive/hive.dart';

@HiveType(typeId: 1)
class MealEntry {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String type;

  @HiveField(3)
  final bool isDetox;

  @HiveField(4)
  final List<String> ingredients;

  @HiveField(5)
  final String steps;

  const MealEntry({
    required this.date,
    required this.title,
    required this.type,
    required this.isDetox,
    required this.ingredients,
    required this.steps,
  });
}

class MealEntryAdapter extends TypeAdapter<MealEntry> {
  @override
  final int typeId = 1;

  @override
  MealEntry read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{};
    for (var i = 0; i < numOfFields; i++) {
      final key = reader.readByte();
      fields[key] = reader.read();
    }
    return MealEntry(
      date: fields[0] as DateTime,
      title: fields[1] as String,
      type: fields[2] as String,
      isDetox: fields[3] as bool,
      ingredients: (fields[4] as List).cast<String>(),
      steps: fields[5] as String,
    );
  }

  @override
  void write(BinaryWriter writer, MealEntry obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.date)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.type)
      ..writeByte(3)
      ..write(obj.isDetox)
      ..writeByte(4)
      ..write(obj.ingredients)
      ..writeByte(5)
      ..write(obj.steps);
  }
}
