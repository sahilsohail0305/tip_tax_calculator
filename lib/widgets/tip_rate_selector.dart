import 'package:flutter/material.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';

class TipRateSelector extends StatelessWidget {
  final double selectedRate;
  final List<double> presets;
  final Function(double) onChanged;

  const TipRateSelector({
    super.key,
    required this.selectedRate,
    required this.presets,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmall = screenWidth < 360;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: presets.asMap().entries.map((entry) {
            final index = entry.key;
            final rate = entry.value;
            final isSelected = (selectedRate - rate).abs() < 0.01;
            final isLast = index == presets.length - 1;

            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : (isSmall ? 4 : 6)),
                child: GestureDetector(
                  onTap: () => onChanged(rate),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmall ? 4 : 6,
                      vertical: isSmall ? 6 : 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? AppTheme.primary : AppTheme.bgMuted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? AppTheme.primary : AppTheme.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        rate == 0 ? 'No Tip' : '${rate.toInt()}%',
                        style: TextStyle(
                          fontSize: isSmall ? 10 : 12,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? Colors.white
                              : AppTheme.textSecondary,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        Text(
          'Custom: ${selectedRate.toStringAsFixed(1)}%',
          style: TextStyle(
            fontSize: isSmall ? 12 : 13,
            fontWeight: FontWeight.w500,
            color: AppTheme.textSecondary,
          ),
        ),
        SliderTheme(
          data: SliderThemeData(
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: AppTheme.primarySurface,
            thumbColor: AppTheme.primary,
            overlayColor: AppTheme.primary.withOpacity(0.12),
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: selectedRate.clamp(0, 50),
            min: 0,
            max: 50,
            divisions: 100,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

// Helper getter used inside build — extracted to avoid context issue
extension on TipRateSelector {
  bool _isSmall(BuildContext context) =>
      MediaQuery.of(context).size.width < 360;
}
