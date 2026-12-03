import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import 'package:plantphyto_ipm/providers/log_book_provider.dart';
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
                final imageFile = File(item.imagePath);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: imageFile.existsSync()
                              ? Image.file(
                                  imageFile,
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                )
                              : Container(
                                  width: 72,
                                  height: 72,
                                  color: AppColors.lightMintSurface,
                                  child: const Icon(Icons.eco, color: AppColors.primaryForestGreen),
                                ),
                        ),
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
}