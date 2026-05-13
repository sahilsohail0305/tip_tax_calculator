import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tip_tax_calculator/provider/calculator_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';
import 'package:tip_tax_calculator/utils/reponsive_utils.dart';
import '../utils/currency_formatter.dart';
import '../widgets/numpad.dart';
import '../widgets/tip_rate_selector.dart';
import '../widgets/app_card.dart';
import '../widgets/summary_row.dart';

class QuickCalculatorScreen extends StatefulWidget {
  const QuickCalculatorScreen({super.key});

  @override
  State<QuickCalculatorScreen> createState() => _QuickCalculatorScreenState();
}

class _QuickCalculatorScreenState extends State<QuickCalculatorScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = ResponsiveUtils(context);

    return Consumer2<CalculatorProvider, SettingsProvider>(
      builder: (context, calc, settings, _) {
        final currency = settings.currencySymbol;
        return Scaffold(
          backgroundColor: AppTheme.bgPrimary,
          body: SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(r.screenPadding,
                        r.isSmall ? 14 : 20, r.screenPadding, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Quick Calculator',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium
                                        ?.copyWith(
                                          fontSize: r.isSmall ? 20 : null,
                                        )),
                                const SizedBox(height: 2),
                                Text('Instant tip & tax',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(fontSize: r.fontSM)),
                              ],
                            ),
                            _RoundTipToggle(
                              value: calc.roundTip,
                              onChanged: calc.setRoundTip,
                              r: r,
                            ),
                          ],
                        ),
                        SizedBox(height: r.gapLarge),

                        // Amount Display
                        _AmountDisplay(
                          displayValue: calc.displayValue,
                          currency: currency,
                          grandTotal: calc.grandTotal,
                          r: r,
                        ),
                        SizedBox(height: r.gapMedium),

                        // Numpad
                        NumPad(
                          onInput: calc.numpadInput,
                          onDelete: calc.numpadDelete,
                          onClear: calc.clearInput,
                        ),
                        SizedBox(height: r.sectionSpacing),

                        // Tip Selector
                        AppCard(
                          elevated: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(r.isSmall ? 5 : 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.primarySurface,
                                      borderRadius:
                                          BorderRadius.circular(r.radiusSM),
                                    ),
                                    child: Icon(
                                        Icons.volunteer_activism_rounded,
                                        color: AppTheme.primary,
                                        size: r.iconXS + 2),
                                  ),
                                  SizedBox(width: r.gapSmall),
                                  Text('Tip Rate',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontSize: r.fontMD)),
                                ],
                              ),
                              SizedBox(height: r.gapMedium),
                              TipRateSelector(
                                selectedRate: calc.tipRate,
                                presets: calc.tipPresets,
                                onChanged: calc.setTipRate,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: r.gapMedium),

                        // Tax Rate Slider
                        AppCard(
                          elevated: true,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(r.isSmall ? 5 : 6),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentLight,
                                      borderRadius:
                                          BorderRadius.circular(r.radiusSM),
                                    ),
                                    child: Icon(Icons.account_balance_rounded,
                                        color: AppTheme.accent,
                                        size: r.iconXS + 2),
                                  ),
                                  SizedBox(width: r.gapSmall),
                                  Text('Tax Rate',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(fontSize: r.fontMD)),
                                  const Spacer(),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: r.isSmall ? 8 : 10,
                                        vertical: r.isSmall ? 3 : 4),
                                    decoration: BoxDecoration(
                                      color: AppTheme.accentLight,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '${calc.taxRate.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: r.fontSM,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.accent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: r.gapSmall),
                              SliderTheme(
                                data: SliderThemeData(
                                  activeTrackColor: AppTheme.accent,
                                  inactiveTrackColor:
                                      AppTheme.accent.withOpacity(0.15),
                                  thumbColor: AppTheme.accent,
                                  overlayColor:
                                      AppTheme.accent.withOpacity(0.12),
                                  trackHeight: r.isSmall ? 3 : 4,
                                  thumbShape: RoundSliderThumbShape(
                                      enabledThumbRadius: r.isSmall ? 8 : 10),
                                ),
                                child: Slider(
                                  value: calc.taxRate.clamp(0, 30),
                                  min: 0,
                                  max: 30,
                                  divisions: 120,
                                  onChanged: calc.setTaxRate,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: r.gapMedium),

                        // Live Summary
                        AppCard(
                          color: AppTheme.primary,
                          elevated: true,
                          child: Column(
                            children: [
                              SummaryRow(
                                label: 'Subtotal',
                                value: CurrencyFormatter.format(
                                    calc.subtotal, currency),
                                valueColor: Colors.white.withOpacity(0.9),
                              ),
                              _divider(),
                              SummaryRow(
                                label:
                                    'Tax (${calc.taxRate.toStringAsFixed(1)}%)',
                                value: CurrencyFormatter.format(
                                    calc.taxAmount, currency),
                                valueColor: Colors.white.withOpacity(0.9),
                              ),
                              _divider(),
                              SummaryRow(
                                label:
                                    'Tip (${calc.tipRate.toStringAsFixed(1)}%)',
                                value: CurrencyFormatter.format(
                                    calc.tipAmount, currency),
                                valueColor: Colors.white.withOpacity(0.9),
                              ),
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child:
                                    Divider(color: Colors.white24, height: 1),
                              ),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Grand Total',
                                      style: TextStyle(
                                          fontSize: r.fontLG,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white)),
                                  Text(
                                    CurrencyFormatter.format(
                                        calc.grandTotal, currency),
                                    style: TextStyle(
                                      fontSize: r.font2XL,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: r.gapMedium),

                        // Save Button
                        SizedBox(
                          width: double.infinity,
                          height: r.buttonHeight,
                          child: ElevatedButton.icon(
                            onPressed: calc.subtotal > 0
                                ? () async {
                                    await calc.saveToHistory(currency);
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text('Saved to history!',
                                              style: TextStyle(
                                                  fontSize: r.fontBase)),
                                          backgroundColor: AppTheme.success,
                                          behavior: SnackBarBehavior.floating,
                                          shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      r.radiusMD)),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppTheme.bgMuted,
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(r.radiusMD)),
                              elevation: 0,
                            ),
                            icon: Icon(Icons.bookmark_add_rounded,
                                size: r.iconSM),
                            label: Text('Save to History',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: r.fontMD)),
                          ),
                        ),
                        SizedBox(height: r.sectionSpacing),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _divider() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 2),
        child: Divider(color: Colors.white10, height: 1),
      );
}

class _AmountDisplay extends StatelessWidget {
  final String displayValue;
  final String currency;
  final double grandTotal;
  final ResponsiveUtils r;

  const _AmountDisplay({
    required this.displayValue,
    required this.currency,
    required this.grandTotal,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: r.isSmall ? 14 : 20, vertical: r.isSmall ? 14 : 20),
      decoration: BoxDecoration(
        color: AppTheme.primarySurface,
        borderRadius: BorderRadius.circular(r.radiusXL),
        border: Border.all(color: AppTheme.primary.withOpacity(0.15)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: r.isSmall ? 7 : 10),
                child: Text(
                  currency,
                  style: TextStyle(
                    fontSize: r.isSmall ? 18 : 24,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  displayValue,
                  style: TextStyle(
                    fontSize: r.fontDisplay,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -2,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          if (grandTotal > 0) ...[
            SizedBox(height: r.isSmall ? 4 : 6),
            Container(
              padding: EdgeInsets.symmetric(
                  horizontal: r.isSmall ? 10 : 12, vertical: r.isSmall ? 3 : 4),
              decoration: BoxDecoration(
                color: AppTheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                'Total: ${CurrencyFormatter.format(grandTotal, currency)}',
                style: TextStyle(
                  fontSize: r.fontSM,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.primary,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RoundTipToggle extends StatelessWidget {
  final bool value;
  final Function(bool) onChanged;
  final ResponsiveUtils r;

  const _RoundTipToggle(
      {required this.value, required this.onChanged, required this.r});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
            horizontal: r.isSmall ? 8 : 12, vertical: r.isSmall ? 6 : 8),
        decoration: BoxDecoration(
          color: value ? AppTheme.primarySurface : AppTheme.bgMuted,
          borderRadius: BorderRadius.circular(r.radiusSM),
          border: Border.all(
            color: value ? AppTheme.primary : AppTheme.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.auto_fix_high_rounded,
                size: r.iconXS,
                color: value ? AppTheme.primary : AppTheme.textMuted),
            SizedBox(width: r.isSmall ? 3 : 4),
            Text(
              'Round',
              style: TextStyle(
                fontSize: r.fontSM,
                fontWeight: FontWeight.w600,
                color: value ? AppTheme.primary : AppTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
