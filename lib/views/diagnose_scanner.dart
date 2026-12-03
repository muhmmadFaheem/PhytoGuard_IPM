import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import 'package:plantphyto_ipm/providers/log_book_provider.dart';
import 'package:provider/provider.dart';
import '../../providers/scanner_provider.dart';
import '../widgets/ipm_protocol_tabs.dart';

class DiagnoseScannerScreen extends StatelessWidget {
  const DiagnoseScannerScreen({super.key});

  void _showSaveDialog(
    BuildContext context,
    String diseaseName,
    double confidence,
    String imagePath,
  ) {
    final locationController = TextEditingController();
    final actionController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Save to Offline Field Logbook'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Field / Plot Location Note',
                hintText: 'e.g., North Greenhouse - Row 4',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: actionController,
              decoration: const InputDecoration(
                labelText: 'IPM Action Taken',
                hintText: 'e.g., Pruned infected leaves + Neem spray',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<LogbookProvider>().saveScanToLogbook(
                cropDisease: diseaseName,
                confidence: confidence,
                imagePath: imagePath,
                fieldLocationNote: locationController.text,
                actionTaken: actionController.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Saved to Hive Field Logbook!'),
                    backgroundColor: AppColors.primaryForestGreen,
                  ),
                );
              }
            },
            child: const Text('Save Record'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scanner = context.watch<ScannerProvider>();
    final result = scanner.currentResult;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Foliar Disease Scanner'),
        actions: [
          if (result != null)
            IconButton(
              onPressed: scanner.clearResult,
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'New Scan',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: scanner.isAnalyzing
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Running TFLite Edge Inference...'),
                  ],
                ),
              )
            : result == null
            ? _buildEmptyScannerState(context, scanner)
            : _buildResultView(context, result, scanner),
      ),
    );
  }

  Widget _buildEmptyScannerState(
    BuildContext context,
    ScannerProvider scanner,
  ) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: AppColors.lightMintSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.biotech_rounded,
              size: 64,
              color: AppColors.primaryForestGreen,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Scan a Plant Leaf',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Capture a well-lit close-up of a single leaf showing symptoms for offline AI diagnosis.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
          if (scanner.errorMessage != null) ...[
            const SizedBox(height: 12),
            Text(
              scanner.errorMessage!,
              style: const TextStyle(color: AppColors.dangerRed, fontSize: 13),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => scanner.scanLeaf(ImageSource.camera),
                icon: const Icon(Icons.camera_alt_rounded),
                label: const Text('Camera'),
              ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: () => scanner.scanLeaf(ImageSource.gallery),
                icon: const Icon(Icons.photo_library_rounded),
                label: const Text('Gallery'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultView(
    BuildContext context,
    dynamic result,
    ScannerProvider scanner,
  ) {
    final bool lowConfidence = result.isLowConfidence;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Scanned Leaf Thumbnail + Confidence Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.file(
                  File(result.imagePath),
                  width: 110,
                  height: 110,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: lowConfidence
                            ? AppColors.alertAmberBg
                            : AppColors.safeGreenBg,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: lowConfidence
                              ? AppColors.alertAmber
                              : AppColors.safeGreen,
                        ),
                      ),
                      child: Text(
                        'Confidence: ${result.confidence.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: lowConfidence
                              ? AppColors.alertAmber
                              : AppColors.safeGreen,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      result.ipmProtocol.commonName,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      result.ipmProtocol.scientificPathogen,
                      style: const TextStyle(
                        fontStyle: FontStyle.italic,
                        fontSize: 13,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Low Confidence Warning Banner (< 60%)
          if (lowConfidence)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.alertAmberBg,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.alertAmber),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: AppColors.alertAmber,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Low confidence (<60%). Please retake a clearer, well-lit close-up photo of the affected leaf.',
                      style: TextStyle(fontSize: 13, color: AppColors.textDark),
                    ),
                  ),
                ],
              ),
            ),

          // Diagnostic Symptoms Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Diagnostic Visual Cues',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    result.ipmProtocol.symptoms,
                    style: const TextStyle(fontSize: 13.5, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 3-Tab IPM Decision Engine
          IpmProtocolTabs(protocol: result.ipmProtocol),
          const SizedBox(height: 16),
          // Save to Hive Logbook Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showSaveDialog(
                context,
                result.ipmProtocol.commonName,
                result.confidence,
                result.imagePath,
              ),
              icon: const Icon(Icons.bookmark_add_rounded),
              label: const Text('Save Inspection to Field Logbook'),
            ),
          ),
        ],
      ),
    );
  }
}
