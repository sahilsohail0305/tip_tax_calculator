import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tip_tax_calculator/model/calculation_history.dart';

class HistoryProvider extends ChangeNotifier {
  List<CalculationHistory> _items = [];

  List<CalculationHistory> get items => _items;
  bool get isEmpty => _items.isEmpty;

  void loadHistory() {
    final box = Hive.box<CalculationHistory>('history');
    _items = box.values.toList().reversed.toList();
    notifyListeners();
  }

  Future<void> deleteItem(CalculationHistory item) async {
    await item.delete();
    loadHistory();
  }

  Future<void> clearAll() async {
    final box = Hive.box<CalculationHistory>('history');
    await box.clear();
    loadHistory();
  }

  double get totalSpent {
    return _items.fold(0, (sum, item) => sum + item.total);
  }

  double get averageTip {
    if (_items.isEmpty) return 0;
    return _items.fold(0.0, (sum, item) => sum + item.tipRate) / _items.length;
  }

  double get averageTax {
    if (_items.isEmpty) return 0;
    return _items.fold(0.0, (sum, item) => sum + item.taxRate) / _items.length;
  }
}
