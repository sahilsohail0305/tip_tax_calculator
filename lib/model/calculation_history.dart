import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

part 'calculation_history.g.dart';

@HiveType(typeId: 0)
class CalculationHistory extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late double subtotal;

  @HiveField(2)
  late double taxRate;

  @HiveField(3)
  late double tipRate;

  @HiveField(4)
  late double taxAmount;

  @HiveField(5)
  late double tipAmount;

  @HiveField(6)
  late double total;

  @HiveField(7)
  late DateTime createdAt;

  @HiveField(8)
  late int splitCount;

  @HiveField(9)
  late double perPersonAmount;

  @HiveField(10)
  late String currency;

  @HiveField(11)
  late String label;

  CalculationHistory({
    String? id,
    required this.subtotal,
    required this.taxRate,
    required this.tipRate,
    required this.taxAmount,
    required this.tipAmount,
    required this.total,
    DateTime? createdAt,
    this.splitCount = 1,
    this.perPersonAmount = 0,
    this.currency = '\$',
    this.label = '',
  }) {
    this.id = id ?? const Uuid().v4();
    this.createdAt = createdAt ?? DateTime.now();
    if (perPersonAmount == 0 && splitCount > 0) {
      this.perPersonAmount = total / splitCount;
    }
  }

  String get formattedDate {
    final now = DateTime.now();
    final diff = now.difference(createdAt);
    if (diff.inDays == 0) return 'Today ${_timeString()}';
    if (diff.inDays == 1) return 'Yesterday ${_timeString()}';
    return '${createdAt.day}/${createdAt.month}/${createdAt.year} ${_timeString()}';
  }

  String _timeString() {
    final h = createdAt.hour.toString().padLeft(2, '0');
    final m = createdAt.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
