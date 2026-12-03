import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/models/scoutinglog_model.dart';
import 'package:plantphyto_ipm/services/hive_logbook_services.dart';

class LogbookProvider extends ChangeNotifier {
  final HiveLogbookService _hiveService = HiveLogbookService();

  List<ScoutingLogModel> _logs = [];
  List<ScoutingLogModel> get logs => _logs;

  void loadLogs() {
    _logs = _hiveService.getAllLogs();
    notifyListeners();
  }

  Future<void> saveScanToLogbook({
    required String cropDisease,
    required double confidence,
    required String imagePath,
    required String fieldLocationNote,
    required String actionTaken,
  }) async {
    final newLog = ScoutingLogModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateTime: DateTime.now(),
      cropDisease: cropDisease,
      confidence: confidence,
      imagePath: imagePath,
      fieldLocationNote: fieldLocationNote.trim().isEmpty
          ? 'Plot A - General Sector'
          : fieldLocationNote.trim(),
      actionTaken: actionTaken.trim().isEmpty
          ? 'Cultural & Biological IPM initiated'
          : actionTaken.trim(),
    );

    await _hiveService.addLog(newLog);
    loadLogs();
  }

  Future<void> deleteLog(String id) async {
    await _hiveService.deleteLog(id);
    loadLogs();
  }
}
