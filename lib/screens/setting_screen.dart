import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tip_tax_calculator/provider/calculator_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/screens/privacy_policy_screen.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';
import 'package:tip_tax_calculator/utils/reponsive_utils.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = ResponsiveUtils(context);

    return Consumer2<SettingsProvider, CalculatorProvider>(
      builder: (context, settings, calc, _) {
        return Scaffold(
          backgroundColor: AppTheme.bgPrimary,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                  r.screenPadding, r.isSmall ? 14 : 20, r.screenPadding, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Text('Settings',
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontSize: r.isSmall ? 20 : null)),
                  const SizedBox(height: 2),
                  Text('Customize your experience',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(fontSize: r.fontSM)),
                  SizedBox(height: r.sectionSpacing),

                  // Currency
                  _SectionHeader('CURRENCY', r: r),
                  SizedBox(height: r.isSmall ? 8 : 10),
                  AppCard(
                    elevated: true,
                    child: Column(
                      children: settings.currencies.map((c) {
                        final isSelected =
                            settings.currencySymbol == c['symbol'];
                        return _SelectionTile(
                          title: c['symbol']!,
                          subtitle: c['name']!,
                          selected: isSelected,
                          onTap: () => settings.setCurrency(c['symbol']!),
                          r: r,
                          trailing: Text(
                            c['symbol']!,
                            style: TextStyle(
                              fontSize: r.fontLG,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? AppTheme.primary
                                  : AppTheme.textMuted,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: r.sectionSpacing),

                  // Default Tip
                  _SectionHeader('DEFAULT TIP RATE', r: r),
                  SizedBox(height: r.isSmall ? 8 : 10),
                  AppCard(
                    elevated: true,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('Default Tip',
                                style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: r.fontBase,
                                    color: AppTheme.textPrimary)),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: r.isSmall ? 10 : 14,
                                  vertical: r.isSmall ? 4 : 6),
                              decoration: BoxDecoration(
                                color: AppTheme.primarySurface,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '${settings.defaultTipRate.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                  fontSize: r.fontMD,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: r.gapSmall),
                        Slider(
                          value: settings.defaultTipRate.clamp(0, 50),
                          min: 0,
                          max: 50,
                          divisions: 100,
                          onChanged: (v) {
                            settings.setDefaultTipRate(v);
                            calc.setTipRate(v);
                          },
                        ),
                        // Quick tip presets
                        Row(
                          children: [0, 10, 15, 18, 20, 25].map((rate) {
                            final selected =
                                (settings.defaultTipRate - rate).abs() < 0.1;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                    right:
                                        rate != 25 ? (r.isSmall ? 3 : 4) : 0),
                                child: GestureDetector(
                                  onTap: () {
                                    settings.setDefaultTipRate(rate.toDouble());
                                    calc.setTipRate(rate.toDouble());
                                  },
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 150),
                                    padding: EdgeInsets.symmetric(
                                        vertical: r.isSmall ? 5 : 6),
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
                                      rate == 0 ? '0' : '$rate%',
                                      style: TextStyle(
                                        fontSize: r.isSmall ? 9 : 11,
                                        fontWeight: FontWeight.w700,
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
                  SizedBox(height: r.sectionSpacing),

                  // Tax Region Presets
                  _SectionHeader('TAX REGION PRESETS', r: r),
                  SizedBox(height: r.isSmall ? 8 : 10),
                  AppCard(
                    elevated: true,
                    child: Column(
                      children: settings.taxPresets.entries.map((entry) {
                        final isSelected = settings.taxRegion == entry.key;
                        return _SelectionTile(
                          title: entry.key,
                          subtitle: entry.value > 0
                              ? '${entry.value}% tax rate'
                              : entry.key == 'No Tax'
                                  ? '0% tax rate'
                                  : 'Set your own rate',
                          selected: isSelected,
                          r: r,
                          onTap: () {
                            settings.setTaxRegion(entry.key);
                            if (entry.key != 'Custom') {
                              calc.setTaxRate(entry.value);
                            }
                          },
                          trailing: entry.value > 0
                              ? Text(
                                  '${entry.value}%',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: r.fontBase,
                                    color: isSelected
                                        ? AppTheme.accent
                                        : AppTheme.textMuted,
                                  ),
                                )
                              : null,
                        );
                      }).toList(),
                    ),
                  ),
                  SizedBox(height: r.sectionSpacing),

                  // Preferences
                  _SectionHeader('PREFERENCES', r: r),
                  SizedBox(height: r.isSmall ? 8 : 10),
                  AppCard(
                    elevated: true,
                    child: Column(
                      children: [
                        _ToggleTile(
                          title: 'Round Tip Amount',
                          subtitle: 'Round tip up to nearest dollar',
                          value: settings.roundTip,
                          r: r,
                          onChanged: (v) {
                            settings.setRoundTip(v);
                            calc.setRoundTip(v);
                          },
                          icon: Icons.auto_fix_high_rounded,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: r.sectionSpacing),

                  // App info
                  AppCard(
                    color: AppTheme.bgMuted,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: r.iconContainerLG,
                              height: r.iconContainerLG,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    AppTheme.primary,
                                    AppTheme.primaryLight
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(r.radiusMD),
                              ),
                              child: Icon(Icons.calculate_rounded,
                                  color: Colors.white,
                                  size: r.isSmall ? 22 : 26),
                            ),
                            SizedBox(width: r.isSmall ? 8 : 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Tip & Tax Calculator',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: r.fontMD,
                                        color: AppTheme.textPrimary)),
                                Text('Version 1.0.0',
                                    style: TextStyle(
                                        fontSize: r.fontSM,
                                        color: AppTheme.textMuted)),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: r.isSmall ? 8 : 12),
                        const Divider(height: 1),
                        SizedBox(height: r.isSmall ? 8 : 12),
                        Text(
                          'Professional financial utility for calculating tips, taxes, and splitting bills with ease.',
                          style: TextStyle(
                              fontSize: r.fontSM,
                              color: AppTheme.textSecondary),
                        ),
                        SizedBox(height: r.isSmall ? 8 : 12),
                        const Divider(height: 1),
                        InkWell(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PrivacyPolicyScreen(),
                            ),
                          ),
                          borderRadius: BorderRadius.circular(r.radiusSM),
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: r.isSmall ? 10 : 12),
                            child: Row(
                              children: [
                                Icon(Icons.privacy_tip_rounded,
                                    size: r.iconSM, color: AppTheme.primary),
                                SizedBox(width: r.isSmall ? 8 : 12),
                                Expanded(
                                  child: Text(
                                    'Privacy Policy',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: r.fontBase,
                                      color: AppTheme.textPrimary,
                                    ),
                                  ),
                                ),
                                Icon(Icons.arrow_forward_ios_rounded,
                                    size: 14, color: AppTheme.textMuted),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final ResponsiveUtils r;
  const _SectionHeader(this.title, {required this.r});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: r.isSmall ? 11 : 13,
        fontWeight: FontWeight.w700,
        color: AppTheme.textMuted,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _SelectionTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;
  final Widget? trailing;
  final ResponsiveUtils r;

  const _SelectionTile({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
    required this.r,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: r.isSmall ? 10 : 12),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: r.isSmall ? 18 : 20,
              height: r.isSmall ? 18 : 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppTheme.primary : AppTheme.border,
                  width: 2,
                ),
                color: selected ? AppTheme.primary : Colors.transparent,
              ),
              child: selected
                  ? Icon(Icons.check_rounded,
                      size: r.isSmall ? 10 : 12, color: Colors.white)
                  : null,
            ),
            SizedBox(width: r.isSmall ? 8 : 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w500,
                        color:
                            selected ? AppTheme.primary : AppTheme.textPrimary,
                        fontSize: r.fontBase,
                      )),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: r.fontXS, color: AppTheme.textMuted)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final Function(bool) onChanged;
  final IconData icon;
  final ResponsiveUtils r;

  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    required this.icon,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(r.isSmall ? 6 : 8),
          decoration: BoxDecoration(
            color: AppTheme.primarySurface,
            borderRadius: BorderRadius.circular(r.radiusSM),
          ),
          child: Icon(icon, color: AppTheme.primary, size: r.iconSM),
        ),
        SizedBox(width: r.isSmall ? 8 : 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: r.fontBase,
                      color: AppTheme.textPrimary)),
              Text(subtitle,
                  style:
                      TextStyle(fontSize: r.fontXS, color: AppTheme.textMuted)),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.primary,
        ),
      ],
    );
  }
}
