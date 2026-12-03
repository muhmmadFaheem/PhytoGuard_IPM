
import 'package:hive/hive.dart';

class ScoutingLogModel extends HiveObject {
  final String id;
  final DateTime dateTime;
  final String cropDisease;
  final double confidence;
  final String imagePath;
  final String fieldLocationNote;
  final String actionTaken;

  ScoutingLogModel({
    required this.id,
    required this.dateTime,
    required this.cropDisease,
    required this.confidence,
    required this.imagePath,
    required this.fieldLocationNote,
    required this.actionTaken,
  });
}

class ScoutingLogAdapter extends TypeAdapter<ScoutingLogModel> {
  @override
  final int typeId = 0;

  @override
  ScoutingLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ScoutingLogModel(
      id: fields[0] as String,
      dateTime: fields[1] as DateTime,
      cropDisease: fields[2] as String,
      confidence: fields[3] as double,
      imagePath: fields[4] as String,
      fieldLocationNote: fields[5] as String,
      actionTaken: fields[6] as String,
    );
  }

  @override
  void write(BinaryWriter writer, ScoutingLogModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.dateTime)
      ..writeByte(2)
      ..write(obj.cropDisease)
      ..writeByte(3)
      ..write(obj.confidence)
      ..writeByte(4)
      ..write(obj.imagePath)
      ..writeByte(5)
      ..write(obj.fieldLocationNote)
      ..writeByte(6)
      ..write(obj.actionTaken);
  }
}
