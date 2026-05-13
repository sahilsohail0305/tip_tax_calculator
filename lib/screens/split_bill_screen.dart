import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:tip_tax_calculator/provider/calculator_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';
import 'package:tip_tax_calculator/utils/reponsive_utils.dart';
import '../utils/currency_formatter.dart';
import '../widgets/app_card.dart';

class SplitBillScreen extends StatefulWidget {
  const SplitBillScreen({super.key});

  @override
  State<SplitBillScreen> createState() => _SplitBillScreenState();
}

class _SplitBillScreenState extends State<SplitBillScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final List<TextEditingController> _controllers = [];

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = ResponsiveUtils(context);

    return Consumer2<CalculatorProvider, SettingsProvider>(
      builder: (context, calc, settings, _) {
        final currency = settings.currencySymbol;
        final hasData = calc.subtotal > 0;

        while (_controllers.length < calc.splitCount) {
          _controllers.add(TextEditingController());
        }
        while (_controllers.length > calc.splitCount) {
          _controllers.last.dispose();
          _controllers.removeLast();
        }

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
                  Text('Split Bill',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontSize: r.isSmall ? 20 : null)),
                  const SizedBox(height: 2),
                  Text('Divide the bill fairly',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: r.fontSM)),
                  SizedBox(height: r.gapLarge),

                  if (!hasData)
                    _noDataCard(r)
                  else ...[
                    // Total display
                    Container(
                      padding: EdgeInsets.all(r.isSmall ? 14 : 20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppTheme.primary, AppTheme.primaryLight],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(r.radiusXL),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Total Bill',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: r.fontSM)),
                                SizedBox(height: r.isSmall ? 2 : 4),
                                Text(
                                  CurrencyFormatter.format(
                                      calc.grandTotal, currency),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: r.font2XL,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Per Person',
                                  style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: r.fontSM)),
                              SizedBox(height: r.isSmall ? 2 : 4),
                              Text(
                                CurrencyFormatter.format(
                                    calc.perPersonAmount, currency),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: r.fontXL,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.gapMedium),

                    // People counter
                    AppCard(
                      elevated: true,
                      child: Column(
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
                                child: Icon(Icons.group_rounded,
                                    color: AppTheme.primary, size: r.iconSM),
                              ),
                              SizedBox(width: r.gapSmall),
                              Expanded(
                                child: Text('Number of People',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontSize: r.fontMD)),
                              ),
                              _CounterButton(
                                icon: Icons.remove_rounded,
                                onTap: () =>
                                    calc.setSplitCount(calc.splitCount - 1),
                                enabled: calc.splitCount > 1,
                                r: r,
                              ),
                              SizedBox(
                                width: r.isSmall ? 38 : 48,
                                child: Center(
                                  child: Text(
                                    '${calc.splitCount}',
                                    style: TextStyle(
                                      fontSize: r.fontXL,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                              _CounterButton(
                                icon: Icons.add_rounded,
                                onTap: () =>
                                    calc.setSplitCount(calc.splitCount + 1),
                                enabled: calc.splitCount < 20,
                                r: r,
                              ),
                            ],
                          ),
                          SizedBox(height: r.isSmall ? 8 : 12),
                          Row(
                            children: [2, 3, 4, 5, 6].map((n) {
                              final selected = calc.splitCount == n;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                      right: n != 6 ? (r.isSmall ? 4 : 6) : 0),
                                  child: GestureDetector(
                                    onTap: () => calc.setSplitCount(n),
                                    child: AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 200),
                                      padding: EdgeInsets.symmetric(
                                          vertical: r.isSmall ? 6 : 8),
                                      decoration: BoxDecoration(
                                        color: selected
                                            ? AppTheme.primary
                                            : AppTheme.bgMuted,
                                        borderRadius:
                                            BorderRadius.circular(r.radiusSM),
                                        border: Border.all(
                                          color: selected
                                              ? AppTheme.primary
                                              : AppTheme.border,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        '$n',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: r.fontBase,
                                          color: selected
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.gapMedium),

                    // Equal / Custom toggle
                    AppCard(
                      elevated: true,
                      child: Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: () => calc.setEqualSplit(true),
                              child: _SplitModeTab(
                                  label: 'Equal Split',
                                  icon: Icons.balance_rounded,
                                  selected: calc.equalSplit,
                                  r: r),
                            ),
                          ),
                          SizedBox(width: r.gapSmall),
                          Expanded(
                            child: GestureDetector(
                              onTap: () => calc.setEqualSplit(false),
                              child: _SplitModeTab(
                                  label: 'Custom Split',
                                  icon: Icons.tune_rounded,
                                  selected: !calc.equalSplit,
                                  r: r),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: r.gapMedium),

                    // Per-person list
                    AppCard(
                      elevated: true,
                      padding: EdgeInsets.all(r.isSmall ? 12 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            calc.equalSplit
                                ? 'Each Person Pays'
                                : 'Custom Amounts',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontSize: r.fontMD),
                          ),
                          SizedBox(height: r.isSmall ? 8 : 12),
                          ...List.generate(calc.splitCount, (i) {
                            return _PersonRow(
                              index: i,
                              amount: calc.equalSplit
                                  ? calc.perPersonAmount
                                  : (calc.customSplits.length > i
                                      ? calc.customSplits[i]
                                      : calc.perPersonAmount),
                              currency: currency,
                              isEqual: calc.equalSplit,
                              controller: _controllers[i],
                              r: r,
                              onChanged: (val) {
                                calc.setCustomSplitAmount(i, val);
                              },
                            );
                          }),
                          if (!calc.equalSplit) ...[
                            const Divider(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Remaining',
                                    style: TextStyle(
                                        fontSize: r.fontSM,
                                        color: AppTheme.textSecondary)),
                                Text(
                                  CurrencyFormatter.format(
                                    (calc.grandTotal -
                                            calc.customSplits
                                                .fold(0.0, (a, b) => a + b))
                                        .abs(),
                                    currency,
                                  ),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: r.fontMD,
                                    color: (calc.grandTotal -
                                                    calc.customSplits.fold(
                                                        0.0, (a, b) => a + b))
                                                .abs() <
                                            0.01
                                        ? AppTheme.success
                                        : AppTheme.accent,
                                  ),
                                ),
                              ],
                            ),
                          ],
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

  Widget _noDataCard(ResponsiveUtils r) {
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
            decoration: const BoxDecoration(
              color: AppTheme.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.group_outlined,
                color: AppTheme.primary, size: r.iconLG),
          ),
          SizedBox(height: r.gapMedium),
          Text('No Amount Entered',
              style: TextStyle(
                  fontSize: r.fontXL,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          SizedBox(height: r.gapSmall),
          Text(
            'Enter an amount on the Quick Calculator tab first, then come back to split the bill.',
            textAlign: TextAlign.center,
            style:
                TextStyle(fontSize: r.fontBase, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _PersonRow extends StatelessWidget {
  final int index;
  final double amount;
  final String currency;
  final bool isEqual;
  final TextEditingController controller;
  final Function(double) onChanged;
  final ResponsiveUtils r;

  const _PersonRow({
    required this.index,
    required this.amount,
    required this.currency,
    required this.isEqual,
    required this.controller,
    required this.onChanged,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: r.isSmall ? 8 : 10),
      child: Row(
        children: [
          Container(
            width: r.isSmall ? 28 : 34,
            height: r.isSmall ? 28 : 34,
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              borderRadius: BorderRadius.circular(r.radiusSM),
            ),
            alignment: Alignment.center,
            child: Text(
              '${index + 1}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: r.fontSM,
                color: AppTheme.primary,
              ),
            ),
          ),
          SizedBox(width: r.isSmall ? 8 : 12),
          Expanded(
            child: Text(
              'Person ${index + 1}',
              style: TextStyle(
                fontSize: r.fontBase,
                fontWeight: FontWeight.w500,
                color: AppTheme.textPrimary,
              ),
            ),
          ),
          if (isEqual)
            Text(
              CurrencyFormatter.format(amount, currency),
              style: TextStyle(
                fontSize: r.fontLG,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            )
          else
            SizedBox(
              width: r.isSmall ? 90 : 110,
              child: TextField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}'))
                ],
                decoration: InputDecoration(
                  prefixText: currency,
                  prefixStyle: TextStyle(
                      fontSize: r.fontBase, color: AppTheme.textPrimary),
                  contentPadding: EdgeInsets.symmetric(
                      horizontal: r.isSmall ? 8 : 10,
                      vertical: r.isSmall ? 8 : 10),
                  filled: true,
                  fillColor: AppTheme.bgMuted,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(r.radiusSM),
                    borderSide: BorderSide.none,
                  ),
                ),
                style: TextStyle(
                  fontSize: r.fontBase,
                  fontWeight: FontWeight.w600,
                ),
                onChanged: (val) {
                  onChanged(double.tryParse(val) ?? 0);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _SplitModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final ResponsiveUtils r;

  const _SplitModeTab(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.r});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: EdgeInsets.symmetric(vertical: r.isSmall ? 8 : 10),
      decoration: BoxDecoration(
        color: selected ? AppTheme.primarySurface : AppTheme.bgMuted,
        borderRadius: BorderRadius.circular(r.radiusSM),
        border: Border.all(
          color: selected ? AppTheme.primary : AppTheme.border,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon,
              size: r.isSmall ? 14 : 16,
              color: selected ? AppTheme.primary : AppTheme.textMuted),
          SizedBox(width: r.isSmall ? 4 : 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: r.isSmall ? 11 : 13,
                fontWeight: FontWeight.w600,
                color: selected ? AppTheme.primary : AppTheme.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool enabled;
  final ResponsiveUtils r;

  const _CounterButton(
      {required this.icon,
      required this.onTap,
      required this.r,
      this.enabled = true});

  @override
  Widget build(BuildContext context) {
    final size = r.isSmall ? 30.0 : 34.0;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: enabled ? AppTheme.primarySurface : AppTheme.bgMuted,
          borderRadius: BorderRadius.circular(r.radiusSM),
          border: Border.all(
            color:
                enabled ? AppTheme.primary.withOpacity(0.3) : AppTheme.border,
          ),
        ),
        child: Icon(icon,
            size: r.isSmall ? 16 : 18,
            color: enabled ? AppTheme.primary : AppTheme.textMuted),
      ),
    );
  }
}
