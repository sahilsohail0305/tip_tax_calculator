import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';

class NumPad extends StatelessWidget {
  final Function(String) onInput;
  final VoidCallback onDelete;
  final VoidCallback? onClear;

  const NumPad({
    super.key,
    required this.onInput,
    required this.onDelete,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildRow(['1', '2', '3']),
        const SizedBox(height: 10),
        _buildRow(['4', '5', '6']),
        const SizedBox(height: 10),
        _buildRow(['7', '8', '9']),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _NumKey(
                label: '.',
                onTap: () {
                  HapticFeedback.lightImpact();
                  onInput('.');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _NumKey(
                label: '0',
                onTap: () {
                  HapticFeedback.lightImpact();
                  onInput('0');
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _NumKey(
                label: '⌫',
                isDelete: true,
                onTap: () {
                  HapticFeedback.lightImpact();
                  onDelete();
                },
                onLongPress: onClear,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRow(List<String> keys) {
    return Row(
      children: keys.map((k) {
        final isFirst = k == keys.first;
        final isLast = k == keys.last;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              left: isFirst ? 0 : 5,
              right: isLast ? 0 : 5,
            ),
            child: _NumKey(
              label: k,
              onTap: () {
                HapticFeedback.lightImpact();
                onInput(k);
              },
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NumKey extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool isDelete;

  const _NumKey({
    required this.label,
    required this.onTap,
    this.onLongPress,
    this.isDelete = false,
  });

  @override
  Widget build(BuildContext context) {
    // NO Expanded here — the caller (Row) wraps this in Expanded
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          color: isDelete ? AppTheme.accentLight : AppTheme.bgCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color:
                isDelete ? AppTheme.accent.withOpacity(0.3) : AppTheme.border,
            width: 1,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: label == '⌫' ? 20 : 22,
              fontWeight: FontWeight.w600,
              color: isDelete ? AppTheme.accent : AppTheme.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
