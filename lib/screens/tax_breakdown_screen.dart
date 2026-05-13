import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:tip_tax_calculator/provider/calculator_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';
import 'package:tip_tax_calculator/utils/reponsive_utils.dart';
import '../utils/currency_formatter.dart';
import '../widgets/app_card.dart';
import '../widgets/summary_row.dart';

class TaxBreakdownScreen extends StatefulWidget {
  const TaxBreakdownScreen({super.key});

  @override
  State<TaxBreakdownScreen> createState() => _TaxBreakdownScreenState();
}

class _TaxBreakdownScreenState extends State<TaxBreakdownScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = ResponsiveUtils(context);

    return Consumer2<CalculatorProvider, SettingsProvider>(
      builder: (context, calc, settings, _) {
        final currency = settings.currencySymbol;
        final hasData = calc.subtotal > 0;

        return Scaffold(
          backgroundColor: AppTheme.bgPrimary,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  r.screenPadding, r.isSmall ? 14 : 20, r.screenPadding, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text('Tax Breakdown',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontSize: r.isSmall ? 20 : null)),
                  const SizedBox(height: 2),
                  Text('Detailed cost analysis',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: r.fontSM)),
                  SizedBox(height: r.gapLarge),

                  if (!hasData)
                    _EmptyState(r: r)
                  else ...[
                    // Donut Chart
                    AppCard(
                      elevated: true,
                      child: Column(
                        children: [
                          Text('Cost Distribution',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontSize: r.fontLG)),
                          SizedBox(height: r.gapLarge),
                          SizedBox(
                            height: r.isSmall ? 160 : 200,
                            child: PieChart(
                              PieChartData(
                                pieTouchData: PieTouchData(
                                  touchCallback: (event, response) {
                                    setState(() {
                                      if (!event.isInterestedForInteractions ||
                                          response == null ||
                                          response.touchedSection == null) {
                                        _touchedIndex = -1;
                                        return;
                                      }
                                      _touchedIndex = response
                                          .touchedSection!.touchedSectionIndex;
                                    });
                                  },
                                ),
                                startDegreeOffset: -90,
                                sectionsSpace: 3,
                                centerSpaceRadius: r.isSmall ? 44 : 55,
                                sections: [
                                  _buildSection(
                                      0,
                                      calc.subtotal,
                                      calc.grandTotal,
                                      'Subtotal',
                                      AppTheme.primary,
                                      r),
                                  _buildSection(
                                      1,
                                      calc.taxAmount,
                                      calc.grandTotal,
                                      'Tax',
                                      AppTheme.accent,
                                      r),
                                  _buildSection(
                                      2,
                                      calc.tipAmount,
                                      calc.grandTotal,
                                      'Tip',
                                      const Color(0xFF9B59B6),
                                      r),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: r.gapMedium),
                          // Legend
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _LegendItem('Subtotal', AppTheme.primary, r),
                              _LegendItem('Tax', AppTheme.accent, r),
                              _LegendItem('Tip', const Color(0xFF9B59B6), r),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.gapMedium),

                    // Detailed Breakdown
                    AppCard(
                      elevated: true,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Detailed Breakdown',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge
                                  ?.copyWith(fontSize: r.fontLG)),
                          SizedBox(height: r.gapMedium),
                          SummaryRow(
                            label: 'Subtotal',
                            value: CurrencyFormatter.format(
                                calc.subtotal, currency),
                            subtitle:
                                '${calc.subtotalPercentOfTotal.toStringAsFixed(1)}% of total',
                          ),
                          const Divider(height: 1),
                          SummaryRow(
                            label: 'Tax Rate Applied',
                            value: '${calc.taxRate.toStringAsFixed(2)}%',
                            valueColor: AppTheme.accent,
                          ),
                          SummaryRow(
                            label: 'Tax Amount',
                            value: CurrencyFormatter.format(
                                calc.taxAmount, currency),
                            subtitle:
                                '${calc.taxPercentOfTotal.toStringAsFixed(1)}% of total',
                            valueColor: AppTheme.accent,
                          ),
                          const Divider(height: 1),
                          SummaryRow(
                            label: 'Tip Rate Applied',
                            value: '${calc.tipRate.toStringAsFixed(1)}%',
                            valueColor: const Color(0xFF9B59B6),
                          ),
                          SummaryRow(
                            label: 'Tip Amount',
                            value: CurrencyFormatter.format(
                                calc.tipAmount, currency),
                            subtitle:
                                '${calc.tipPercentOfTotal.toStringAsFixed(1)}% of total',
                            valueColor: const Color(0xFF9B59B6),
                          ),
                          const Divider(height: 1),
                          const SizedBox(height: 4),
                          SummaryRow(
                            label: 'Subtotal + Tax',
                            value: CurrencyFormatter.format(
                                calc.totalBeforeTip, currency),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: EdgeInsets.all(r.isSmall ? 12 : 14),
                            decoration: BoxDecoration(
                              color: AppTheme.primarySurface,
                              borderRadius: BorderRadius.circular(r.radiusMD),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Grand Total',
                                  style: TextStyle(
                                    fontSize: r.fontLG,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  CurrencyFormatter.format(
                                      calc.grandTotal, currency),
                                  style: TextStyle(
                                    fontSize: r.font2XL,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.gapMedium),

                    // Effective rates
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: 'Effective Tax',
                            value:
                                '${(calc.taxAmount / calc.subtotal * 100).toStringAsFixed(2)}%',
                            icon: Icons.account_balance_rounded,
                            color: AppTheme.accent,
                            r: r,
                          ),
                        ),
                        SizedBox(width: r.isSmall ? 8 : 12),
                        Expanded(
                          child: _StatCard(
                            label: 'Effective Tip',
                            value:
                                '${(calc.tipAmount / calc.subtotal * 100).toStringAsFixed(2)}%',
                            icon: Icons.volunteer_activism_rounded,
                            color: const Color(0xFF9B59B6),
                            r: r,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: r.isSmall ? 8 : 12),

                    // Total overhead
                    AppCard(
                      color: AppTheme.bgMuted,
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(r.isSmall ? 8 : 10),
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(r.radiusSM),
                            ),
                            child: Icon(Icons.info_outline_rounded,
                                color: AppTheme.primary, size: r.iconSM),
                          ),
                          SizedBox(width: r.isSmall ? 8 : 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Total Overhead',
                                  style: TextStyle(
                                      fontSize: r.fontSM,
                                      color: AppTheme.textSecondary),
                                ),
                                Text(
                                  CurrencyFormatter.format(
                                      calc.taxAmount + calc.tipAmount,
                                      currency),
                                  style: TextStyle(
                                    fontSize: r.fontLG,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('% Over Base',
                                  style: TextStyle(
                                      fontSize: r.fontXS,
                                      color: AppTheme.textMuted)),
                              Text(
                                '+${((calc.taxAmount + calc.tipAmount) / calc.subtotal * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: r.fontLG,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  PieChartSectionData _buildSection(int index, double value, double total,
      String label, Color color, ResponsiveUtils r) {
    final isTouched = index == _touchedIndex;
    final pct = total > 0 ? (value / total * 100) : 0;
    return PieChartSectionData(
      color: color,
      value: value > 0 ? value : 0.01,
      title: isTouched ? '${pct.toStringAsFixed(1)}%' : '',
      radius: isTouched ? (r.isSmall ? 48 : 60) : (r.isSmall ? 40 : 50),
      titleStyle: TextStyle(
          fontSize: r.isSmall ? 10 : 12,
          fontWeight: FontWeight.w700,
          color: Colors.white),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final String label;
  final Color color;
  final ResponsiveUtils r;
  const _LegendItem(this.label, this.color, this.r);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: r.isSmall ? 8 : 10,
          height: r.isSmall ? 8 : 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        SizedBox(width: r.isSmall ? 4 : 6),
        Text(label,
            style:
                TextStyle(fontSize: r.fontSM, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final ResponsiveUtils r;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.isSmall ? 12 : 16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(r.radiusLG),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: r.isSmall ? 16 : 20),
          SizedBox(height: r.isSmall ? 6 : 8),
          Text(value,
              style: TextStyle(
                  fontSize: r.fontXL,
                  fontWeight: FontWeight.w700,
                  color: color)),
          Text(label,
              style:
                  TextStyle(fontSize: r.fontXS, color: AppTheme.textSecondary)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final ResponsiveUtils r;
  const _EmptyState({required this.r});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(r.isSmall ? 28 : 40),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(r.radiusXL),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(r.isSmall ? 16 : 20),
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.calculate_outlined,
                color: AppTheme.primary, size: r.iconLG),
          ),
          SizedBox(height: r.gapMedium),
          Text('No Calculation Yet',
              style: TextStyle(
                  fontSize: r.fontXL,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          SizedBox(height: r.gapSmall),
          Text(
            'Enter an amount on the Quick Calculator tab to see the full tax & tip breakdown.',
            textAlign: TextAlign.center,
            style:
                TextStyle(fontSize: r.fontBase, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
