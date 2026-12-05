import 'dart:io';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:plantphyto_ipm/models/scoutinglog_model.dart';
import 'package:share_plus/share_plus.dart';

class CsvExportService {
  static Future<void> exportAndShareLogs(List<ScoutingLogModel> logs) async {
    if (logs.isEmpty) return;

    final StringBuffer csvBuffer = StringBuffer();

    // CSV Header Row
    csvBuffer.writeln(
      'Record ID,Date & Time,Detected Crop & Disease,Confidence (%),Field Location Note,IPM Action Taken',
    );

    // CSV Data Rows
    for (final log in logs) {
      final formattedDate =
          DateFormat('yyyy-MM-dd HH:mm').format(log.dateTime);
      final disease = _escapeCsv(log.cropDisease);
      final confidence = log.confidence.toStringAsFixed(1);
      final location = _escapeCsv(log.fieldLocationNote);
      final action = _escapeCsv(log.actionTaken);

      csvBuffer.writeln(
        '${log.id},"$formattedDate",$disease,$confidence,$location,$action',
      );
    }

    // Save temporary CSV file
    final Directory tempDir = await getTemporaryDirectory();
    final String timestamp =
        DateFormat('yyyyMMdd_HHmm').format(DateTime.now());
    final File csvFile =
        File('${tempDir.path}/PhytoGuard_Scouting_Report_$timestamp.csv');

    await csvFile.writeAsString(csvBuffer.toString());

    // Open native share sheet (WhatsApp, Gmail, Drive, etc.)
    await Share.shareXFiles(
      [XFile(csvFile.path)],
      subject: 'PhytoGuard IPM - Field Scouting Report',
      text: 'Attached is the offline field scouting & IPM logbook report.',
    );
  }

  static String _escapeCsv(String value) {
    final cleaned = value.replaceAll('"', '""').replaceAll('\n', ' ');
    return '"$cleaned"';
  }
}
