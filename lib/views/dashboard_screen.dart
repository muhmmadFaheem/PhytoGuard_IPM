import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import 'package:plantphyto_ipm/providers/log_book_provider.dart';
import 'package:provider/provider.dart';
import '../../providers/scanner_provider.dart';
import '../../providers/weather_provider.dart';
import '../widgets/weather_risk_card.dart';
import 'package:image_picker/image_picker.dart';

class HomeDashboardScreen extends StatelessWidget {
  final VoidCallback onNavigateToScanner;

  const HomeDashboardScreen({super.key, required this.onNavigateToScanner});

  @override
  Widget build(BuildContext context) {
    final weatherProvider = context.watch<WeatherProvider>();
    final logbookProvider = context.watch<LogbookProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.spa_rounded, size: 24),
            SizedBox(width: 8),
            Text(
              'PhytoGuard IPM',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Epidemiological Microclimate Alert',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 10),
            if (weatherProvider.isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (weatherProvider.weatherRisk != null)
              WeatherRiskCard(
                risk: weatherProvider.weatherRisk!,
                onRefresh: () => weatherProvider.loadWeatherRisk(),
              ),
            const SizedBox(height: 22),

            // Quick Foliar Scan Action Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryForestGreen, Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Offline AI Foliar Diagnostics',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Detect crop pathogens on-device and get eco-first Cultural & Biological IPM protocols.',
                    style: TextStyle(color: Colors.white70, fontSize: 13.5),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: AppColors.primaryForestGreen,
                          ),
                          onPressed: () {
                            context.read<ScannerProvider>().scanLeaf(
                              ImageSource.camera,
                            );
                            onNavigateToScanner();
                          },
                          icon: const Icon(Icons.camera_alt_rounded),
                          label: const Text(
                            'Capture Leaf',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white70),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () {
                          context.read<ScannerProvider>().scanLeaf(
                            ImageSource.gallery,
                          );
                          onNavigateToScanner();
                        },
                        icon: const Icon(Icons.photo_library_rounded),
                        label: const Text('Gallery'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Field Scouting Summary
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                leading: const CircleAvatar(
                  backgroundColor: AppColors.lightMintSurface,
                  child: Icon(
                    Icons.analytics_outlined,
                    color: AppColors.primaryForestGreen,
                  ),
                ),
                title: const Text(
                  'Offline Field Scouting Records',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  '${logbookProvider.logs.length} inspection(s) stored locally in Hive DB',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
