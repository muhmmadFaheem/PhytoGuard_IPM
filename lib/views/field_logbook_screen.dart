import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import 'package:plantphyto_ipm/providers/log_book_provider.dart';
import 'package:plantphyto_ipm/services/csv_export_service.dart';
import 'package:provider/provider.dart';

class FieldLogbookScreen extends StatelessWidget {
  const FieldLogbookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final logbook = context.watch<LogbookProvider>();
    final logs = logbook.logs;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline Field Logbook'),
        actions: [
          if (logs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.ios_share_rounded),
              tooltip: 'Export CSV Report',
              onPressed: () async {
                try {
                  await CsvExportService.exportAndShareLogs(logs);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Export failed: $e'),
                        backgroundColor: AppColors.dangerRed,
                      ),
                    );
                  }
                }
              },
            ),
        ],
      ),
      body: logs.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 60, color: AppColors.textMuted),
                  SizedBox(height: 12),
                  Text(
                    'No field scouting records yet.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Scan a leaf and save your diagnosis for offline tracking.',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: logs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = logs[index];
                final formattedDate = DateFormat('dd MMM yyyy • hh:mm a').format(item.dateTime);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildThumbnail(item.imagePath),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.cropDisease,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$formattedDate (${item.confidence.toStringAsFixed(1)}%)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '📍 ${item.fieldLocationNote}',
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                              ),
                              Text(
                                '✅ ${item.actionTaken}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.primaryForestGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.dangerRed),
                          onPressed: () => logbook.deleteLog(item.id),
                          tooltip: 'Delete Log',
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildThumbnail(String imagePath) {
    if (kIsWeb) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          imagePath,
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallbackIcon(),
        ),
      );
    }

    final imageFile = File(imagePath);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: imageFile.existsSync()
          ? Image.file(
              imageFile,
              width: 72,
              height: 72,
              fit: BoxFit.cover,
            )
          : _fallbackIcon(),
    );
  }

  Widget _fallbackIcon() {
    return Container(
      width: 72,
      height: 72,
      color: AppColors.lightMintSurface,
      child: const Icon(Icons.eco, color: AppColors.primaryForestGreen),
    );
  }
}
