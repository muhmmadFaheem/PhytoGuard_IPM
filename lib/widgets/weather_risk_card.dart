import 'package:flutter/material.dart';
import 'package:plantphyto_ipm/constants/app_colors.dart';
import '../../models/weather_risk_model.dart';

class WeatherRiskCard extends StatelessWidget {
  final WeatherRiskModel risk;
  final VoidCallback onRefresh;

  const WeatherRiskCard({
    super.key,
    required this.risk,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    Color bgColor;
    Color accentColor;
    IconData statusIcon;

    switch (risk.category) {
      case RiskCategory.highFungalOomycete:
        bgColor = AppColors.dangerRedBg;
        accentColor = AppColors.dangerRed;
        statusIcon = Icons.water_drop_rounded;
        break;
      case RiskCategory.highBacterialVector:
        bgColor = AppColors.alertAmberBg;
        accentColor = AppColors.alertAmber;
        statusIcon = Icons.bug_report_rounded;
        break;
      case RiskCategory.lowModerate:
        bgColor = AppColors.safeGreenBg;
        accentColor = AppColors.safeGreen;
        statusIcon = Icons.verified_user_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.5), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: accentColor.withOpacity(0.15),
                child: Icon(statusIcon, color: accentColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      risk.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: accentColor,
                      ),
                    ),
                    Text(
                      '${risk.locationName} • ${risk.temperatureC.toStringAsFixed(1)}°C | ${risk.humidityPercent}% RH',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRefresh,
                icon: Icon(Icons.refresh_rounded, color: accentColor),
                tooltip: 'Refresh Microclimate',
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            risk.advice,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.4,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    );
  }
}
