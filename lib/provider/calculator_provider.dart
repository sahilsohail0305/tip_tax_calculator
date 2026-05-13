import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:tip_tax_calculator/model/calculation_history.dart';
import 'package:tip_tax_calculator/provider/setting_provider.dart';
import 'dart:math';

class CalculatorProvider extends ChangeNotifier {
  // Input
  String _displayValue = '0';
  double _subtotal = 0.0;
  double _tipRate = 15.0;
  double _taxRate = 8.5;
  int _splitCount = 1;
  bool _equalSplit = true;
  List<double> _customSplits = [];
  bool _roundTip = false;

  // Getters
  String get displayValue => _displayValue;
  double get subtotal => _subtotal;
  double get tipRate => _tipRate;
  double get taxRate => _taxRate;
  int get splitCount => _splitCount;
  bool get equalSplit => _equalSplit;
  List<double> get customSplits => _customSplits;
  bool get roundTip => _roundTip;

  // Computed values
  double get taxAmount => _subtotal * (_taxRate / 100);
  double get tipAmount {
    double raw = _subtotal * (_tipRate / 100);
    if (_roundTip) return raw.ceilToDouble();
    return double.parse(raw.toStringAsFixed(2));
  }

  double get totalBeforeTip => _subtotal + taxAmount;
  double get grandTotal => _subtotal + taxAmount + tipAmount;
  double get perPersonAmount =>
      _splitCount > 0 ? grandTotal / _splitCount : grandTotal;

  // Percentage breakdowns
  double get taxPercentOfTotal =>
      grandTotal > 0 ? (taxAmount / grandTotal) * 100 : 0;
  double get tipPercentOfTotal =>
      grandTotal > 0 ? (tipAmount / grandTotal) * 100 : 0;
  double get subtotalPercentOfTotal =>
      grandTotal > 0 ? (_subtotal / grandTotal) * 100 : 0;

  void initFromSettings(SettingsProvider settings) {
    _tipRate = settings.defaultTipRate;
    _taxRate = settings.defaultTaxRate;
    _roundTip = settings.roundTip;
    notifyListeners();
  }

  // Numpad input
  void numpadInput(String value) {
    if (_displayValue == '0' && value != '.') {
      _displayValue = value;
    } else if (value == '.' && _displayValue.contains('.')) {
      return;
    } else if (_displayValue.length >= 10) {
      return;
    } else {
      _displayValue += value;
    }
    _subtotal = double.tryParse(_displayValue) ?? 0.0;
    notifyListeners();
  }

  void numpadDelete() {
    if (_displayValue.length <= 1) {
      _displayValue = '0';
      _subtotal = 0;
    } else {
      _displayValue = _displayValue.substring(0, _displayValue.length - 1);
      _subtotal = double.tryParse(_displayValue) ?? 0.0;
    }
    notifyListeners();
  }

  void clearInput() {
    _displayValue = '0';
    _subtotal = 0;
    notifyListeners();
  }

  void setTipRate(double rate) {
    _tipRate = rate;
    notifyListeners();
  }

  void setTaxRate(double rate) {
    _taxRate = rate;
    notifyListeners();
  }

  void setSplitCount(int count) {
    _splitCount = max(1, count);
    _customSplits = List.filled(_splitCount, perPersonAmount);
    notifyListeners();
  }

  void setEqualSplit(bool value) {
    _equalSplit = value;
    if (value) {
      _customSplits = List.filled(_splitCount, perPersonAmount);
    }
    notifyListeners();
  }

  void setCustomSplitAmount(int index, double amount) {
    if (index < _customSplits.length) {
      _customSplits[index] = amount;
      notifyListeners();
    }
  }

  void setRoundTip(bool value) {
    _roundTip = value;
    notifyListeners();
  }

  void setSubtotal(double value) {
    _subtotal = value;
    _displayValue =
        value.toStringAsFixed(value.truncateToDouble() == value ? 0 : 2);
    notifyListeners();
  }

  // Save to history
  Future<void> saveToHistory(String currency, {String label = ''}) async {
    if (_subtotal <= 0) return;
    final box = Hive.box<CalculationHistory>('history');
    final entry = CalculationHistory(
      subtotal: _subtotal,
      taxRate: _taxRate,
      tipRate: _tipRate,
      taxAmount: taxAmount,
      tipAmount: tipAmount,
      total: grandTotal,
      splitCount: _splitCount,
      perPersonAmount: perPersonAmount,
      currency: currency,
      label: label,
    );
    await box.add(entry);
  }

  // Common tip presets
  final List<double> tipPresets = [0, 5, 10, 15, 18, 20, 25];
}
