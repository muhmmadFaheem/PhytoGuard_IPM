import 'package:hive_flutter/hive_flutter.dart';
import 'package:plantphyto_ipm/models/scoutinglog_model.dart';

class HiveLogbookService {
  static const String boxName = 'scouting_logs_box';

  static Future<void> initHive() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ScoutingLogAdapter());
    }
    await Hive.openBox<ScoutingLogModel>(boxName);
  }

  Box<ScoutingLogModel> get _box => Hive.box<ScoutingLogModel>(boxName);

  List<ScoutingLogModel> getAllLogs() {
    final logs = _box.values.toList();
    // Sort newest first
    logs.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return logs;
  }

  Future<void> addLog(ScoutingLogModel log) async {
    await _box.put(log.id, log);
  }

  Future<void> deleteLog(String id) async {
    await _box.delete(id);
  }

  Future<void> clearAllLogs() async {
    await _box.clear();
  }
}
