import 'package:hive_flutter/hive_flutter.dart';
part 'activity_model.g.dart';

@HiveType(typeId: 1)
class ActivityModel {
  @HiveField(0)
  Duration timer;
  @HiveField(1)
  DateTime dateStarted;
  @HiveField(2)
  String category;
  @HiveField(3)
  String name;
  ActivityModel(
      {required this.category,
      required this.dateStarted,
      required this.name,
      required this.timer});
}

class DurationAdapter extends TypeAdapter<Duration> {
  @override
  final typeId = 2; // Choose a unique typeId (2-223)

  @override
  Duration read(BinaryReader reader) {
    final seconds = reader.readInt(); // Read seconds instead of microseconds
    return Duration(seconds: seconds); // Create Duration from seconds
  }

  @override
  void write(BinaryWriter writer, Duration obj) {
    writer.writeInt(obj.inSeconds); // Write seconds instead of microseconds
  }
}
