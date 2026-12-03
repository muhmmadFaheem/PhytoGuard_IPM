import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import 'package:plantphyto_ipm/models/ipm_protocol_models.dart';

class IpmProtocolTabs extends StatelessWidget {
  final IpmProtocolModel protocol;

  const IpmProtocolTabs({super.key, required this.protocol});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Integrated Pest Management (IPM) Protocol',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryForestGreen,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: AppColors.lightMintSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TabBar(
              indicator: BoxDecoration(
                color: AppColors.primaryForestGreen,
                borderRadius: BorderRadius.circular(10),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.primaryForestGreen,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              tabs: const [
                Tab(text: '1. Cultural'),
                Tab(text: '2. Biological'),
                Tab(text: '3. Chemical'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 175,
            child: TabBarView(
              children: [
                _buildProtocolCard(
                  icon: Icons.agriculture_rounded,
                  title: 'Agronomic & Cultural Control (First Line)',
                  body: protocol.culturalControl,
                  accent: AppColors.primaryForestGreen,
                ),
                _buildProtocolCard(
                  icon: Icons.eco_rounded,
                  title: 'Biological & Botanical Antagonists',
                  body: protocol.biologicalControl,
                  accent: AppColors.secondaryLeafGreen,
                ),
                _buildProtocolCard(
                  icon: Icons.warning_amber_rounded,
                  title: 'Chemical Control (Last Resort / ETL)',
                  body: protocol.chemicalControl,
                  accent: AppColors.dangerRed,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProtocolCard({
    required IconData icon,
    required String title,
    required String body,
    required Color accent,
  }) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: accent, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                body,
                style: const TextStyle(
                  fontSize: 13.5,
                  height: 1.45,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
