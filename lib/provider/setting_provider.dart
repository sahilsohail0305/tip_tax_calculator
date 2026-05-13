import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  static const String _currencyKey = 'currency_symbol';
  static const String _defaultTipKey = 'default_tip';
  static const String _defaultTaxKey = 'default_tax';
  static const String _taxRegionKey = 'tax_region';
  static const String _roundTipKey = 'round_tip';

  String _currencySymbol = '\$';
  double _defaultTipRate = 15.0;
  double _defaultTaxRate = 8.5;
  String _taxRegion = 'Custom';
  bool _roundTip = false;

  String get currencySymbol => _currencySymbol;
  double get defaultTipRate => _defaultTipRate;
  double get defaultTaxRate => _defaultTaxRate;
  String get taxRegion => _taxRegion;
  bool get roundTip => _roundTip;

  final Map<String, double> taxPresets = {
    'Custom': 0.0,
    'CA (Sales)': 7.25,
    'NY (Sales)': 4.0,
    'TX (Sales)': 6.25,
    'FL (Sales)': 6.0,
    'UK (VAT)': 20.0,
    'EU (VAT)': 21.0,
    'AU (GST)': 10.0,
    'PK (GST)': 17.0,
    'IN (GST)': 18.0,
    'No Tax': 0.0,
  };

  final List<Map<String, dynamic>> currencies = [
    {'symbol': '\$', 'name': 'USD – US Dollar'},
    {'symbol': '€', 'name': 'EUR – Euro'},
    {'symbol': '£', 'name': 'GBP – British Pound'},
    {'symbol': '¥', 'name': 'JPY – Japanese Yen'},
    {'symbol': '₹', 'name': 'INR – Indian Rupee'},
    {'symbol': '₨', 'name': 'PKR – Pakistani Rupee'},
    {'symbol': 'A\$', 'name': 'AUD – Australian Dollar'},
    {'symbol': 'C\$', 'name': 'CAD – Canadian Dollar'},
    {'symbol': '฿', 'name': 'THB – Thai Baht'},
    {'symbol': 'د.إ', 'name': 'AED – UAE Dirham'},
    {'symbol': '﷼', 'name': 'SAR – Saudi Riyal'},
  ];

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _currencySymbol = prefs.getString(_currencyKey) ?? '\$';
    _defaultTipRate = prefs.getDouble(_defaultTipKey) ?? 15.0;
    _defaultTaxRate = prefs.getDouble(_defaultTaxKey) ?? 8.5;
    _taxRegion = prefs.getString(_taxRegionKey) ?? 'Custom';
    _roundTip = prefs.getBool(_roundTipKey) ?? false;
    notifyListeners();
  }

  Future<void> setCurrency(String symbol) async {
    _currencySymbol = symbol;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, symbol);
    notifyListeners();
  }

  Future<void> setDefaultTipRate(double rate) async {
    _defaultTipRate = rate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_defaultTipKey, rate);
    notifyListeners();
  }

  Future<void> setDefaultTaxRate(double rate) async {
    _defaultTaxRate = rate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_defaultTaxKey, rate);
    notifyListeners();
  }

  Future<void> setTaxRegion(String region) async {
    _taxRegion = region;
    if (region != 'Custom' && taxPresets.containsKey(region)) {
      _defaultTaxRate = taxPresets[region]!;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_defaultTaxKey, _defaultTaxRate);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_taxRegionKey, region);
    notifyListeners();
  }

  Future<void> setRoundTip(bool value) async {
    _roundTip = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_roundTipKey, value);
    notifyListeners();
  }
}
