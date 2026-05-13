import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:tip_tax_calculator/model/calculation_history.dart';
import 'package:tip_tax_calculator/provider/history_provider.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'package:tip_tax_calculator/utils/app_theme.dart';
import 'package:tip_tax_calculator/utils/reponsive_utils.dart';
import '../utils/currency_formatter.dart';
import '../widgets/app_card.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HistoryProvider>().loadHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final r = ResponsiveUtils(context);

    return Consumer2<HistoryProvider, SettingsProvider>(
      builder: (context, history, settings, _) {
        final currency = settings.currencySymbol;

        return Scaffold(
          backgroundColor: AppTheme.bgPrimary,
          body: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(
                      r.screenPadding, r.isSmall ? 14 : 20, r.screenPadding, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('History',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontSize: r.isSmall ? 20 : null)),
                          Text('${history.items.length} records saved',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(fontSize: r.fontSM)),
                        ],
                      ),
                      if (history.items.isNotEmpty)
                        TextButton.icon(
                          onPressed: () => _confirmClear(context, history),
                          icon:
                              Icon(Icons.delete_sweep_rounded, size: r.iconSM),
                          label: Text('Clear All',
                              style: TextStyle(fontSize: r.fontBase)),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error,
                          ),
                        ),
                    ],
                  ),
                ),

                if (history.items.isNotEmpty) ...[
                  SizedBox(height: r.gapMedium),
                  // Stats row
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: r.screenPadding),
                    child: Row(
                      children: [
                        Expanded(
                          child: _StatChip(
                            label: 'Total Spent',
                            value: CurrencyFormatter.formatShort(
                                history.totalSpent, currency),
                            color: AppTheme.primary,
                            r: r,
                          ),
                        ),
                        SizedBox(width: r.isSmall ? 6 : 10),
                        Expanded(
                          child: _StatChip(
                            label: 'Avg Tip',
                            value: '${history.averageTip.toStringAsFixed(1)}%',
                            color: const Color(0xFF9B59B6),
                            r: r,
                          ),
                        ),
                        SizedBox(width: r.isSmall ? 6 : 10),
                        Expanded(
                          child: _StatChip(
                            label: 'Avg Tax',
                            value: '${history.averageTax.toStringAsFixed(1)}%',
                            color: AppTheme.accent,
                            r: r,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: r.gapMedium),

                Expanded(
                  child: history.isEmpty
                      ? _EmptyHistory(r: r)
                      : ListView.separated(
                          padding: EdgeInsets.fromLTRB(
                              r.screenPadding, 0, r.screenPadding, 24),
                          itemCount: history.items.length,
                          separatorBuilder: (_, __) =>
                              SizedBox(height: r.isSmall ? 8 : 10),
                          itemBuilder: (context, index) {
                            final item = history.items[index];
                            return _HistoryTile(
                              item: item,
                              currency: currency,
                              onDelete: () => history.deleteItem(item),
                              r: r,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmClear(BuildContext context, HistoryProvider history) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear History?'),
        content:
            const Text('All saved calculations will be permanently deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              history.clearAll();
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final CalculationHistory item;
  final String currency;
  final VoidCallback onDelete;
  final ResponsiveUtils r;

  const _HistoryTile({
    required this.item,
    required this.currency,
    required this.onDelete,
    required this.r,
  });

  @override
  Widget build(BuildContext context) {
    final cur = item.currency.isNotEmpty ? item.currency : currency;
    return Slidable(
      key: ValueKey(item.id),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: AppTheme.error,
            foregroundColor: Colors.white,
            icon: Icons.delete_rounded,
            label: 'Delete',
            borderRadius:
                const BorderRadius.horizontal(right: Radius.circular(16)),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(r.radiusLG),
          border: Border.all(color: AppTheme.border),
        ),
        child: Padding(
          padding: EdgeInsets.all(r.isSmall ? 12 : 16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: r.iconContainerMD,
                    height: r.iconContainerMD,
                    decoration: BoxDecoration(
                      color: AppTheme.primarySurface,
                      borderRadius: BorderRadius.circular(r.radiusMD),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      cur,
                      style: TextStyle(
                        fontSize: r.isSmall ? 14 : 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),
                  SizedBox(width: r.isSmall ? 8 : 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.label.isNotEmpty ? item.label : 'Calculation',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: r.fontMD,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        Text(
                          item.formattedDate,
                          style: TextStyle(
                            fontSize: r.fontXS,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(item.total, cur),
                        style: TextStyle(
                          fontSize: r.fontLG,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.primary,
                        ),
                      ),
                      if (item.splitCount > 1)
                        Text(
                          '÷${item.splitCount} = ${CurrencyFormatter.format(item.perPersonAmount, cur)}',
                          style: TextStyle(
                            fontSize: r.fontXS,
                            color: AppTheme.textMuted,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: r.isSmall ? 8 : 12),
              Container(
                padding: EdgeInsets.all(r.isSmall ? 8 : 10),
                decoration: BoxDecoration(
                  color: AppTheme.bgMuted,
                  borderRadius: BorderRadius.circular(r.radiusSM),
                ),
                child: Row(
                  children: [
                    _InfoChip(
                      label: 'Sub',
                      value: CurrencyFormatter.format(item.subtotal, cur),
                      color: AppTheme.textSecondary,
                      r: r,
                    ),
                    _divider(),
                    _InfoChip(
                      label: 'Tax ${item.taxRate.toStringAsFixed(1)}%',
                      value: CurrencyFormatter.format(item.taxAmount, cur),
                      color: AppTheme.accent,
                      r: r,
                    ),
                    _divider(),
                    _InfoChip(
                      label: 'Tip ${item.tipRate.toStringAsFixed(1)}%',
                      value: CurrencyFormatter.format(item.tipAmount, cur),
                      color: const Color(0xFF9B59B6),
                      r: r,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() => Container(
        width: 1,
        height: 28,
        color: AppTheme.border,
        margin: EdgeInsets.symmetric(horizontal: r.isSmall ? 6 : 8),
      );
}

class _InfoChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final ResponsiveUtils r;

  const _InfoChip(
      {required this.label,
      required this.value,
      required this.color,
      required this.r});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(label,
              style: TextStyle(fontSize: r.fontXS, color: color),
              textAlign: TextAlign.center),
          const SizedBox(height: 2),
          Text(value,
              style: TextStyle(
                  fontSize: r.isSmall ? 10 : 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final ResponsiveUtils r;

  const _StatChip(
      {required this.label,
      required this.value,
      required this.color,
      required this.r});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: r.isSmall ? 8 : 12, vertical: r.isSmall ? 8 : 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(r.radiusMD),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: r.isSmall ? 12 : 15,
                  fontWeight: FontWeight.w700,
                  color: color),
              overflow: TextOverflow.ellipsis),
          Text(label,
              style:
                  TextStyle(fontSize: r.fontXS, color: AppTheme.textSecondary),
              textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  final ResponsiveUtils r;
  const _EmptyHistory({required this.r});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(r.isSmall ? 18 : 24),
            decoration: const BoxDecoration(
              color: AppTheme.primarySurface,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.history_rounded,
                color: AppTheme.primary, size: r.iconLG),
          ),
          SizedBox(height: r.gapLarge),
          Text('No History Yet',
              style: TextStyle(
                  fontSize: r.fontXL,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary)),
          SizedBox(height: r.gapSmall),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: r.isSmall ? 28 : 40),
            child: Text(
              'Your saved calculations will appear here. Start calculating to build your history.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: r.fontBase, color: AppTheme.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
