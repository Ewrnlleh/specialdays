import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/special_day.dart';

class SpecialDaysDataset {
  final String version;
  final String country;
  final List<int> supportedYears;
  final List<SpecialDay> days;

  const SpecialDaysDataset({
    required this.version,
    required this.country,
    required this.supportedYears,
    required this.days,
  });

  factory SpecialDaysDataset.fromJson(Map<String, dynamic> json) {
    final rawDays = json['days'];
    if (rawDays is! List) {
      throw const FormatException('Missing "days" array in special days JSON.');
    }

    final parsedDays = rawDays
        .whereType<Map<String, dynamic>>()
        .map(SpecialDay.fromJson)
        .toList(growable: false);

    final yearSet = <int>{};
    final rawYears = json['supportedYears'];
    if (rawYears is List) {
      for (final item in rawYears) {
        if (item is int && item >= 2020 && item <= 2100) {
          yearSet.add(item);
        }
      }
    }
    for (final day in parsedDays) {
      if (!day.isRecurringYearly) {
        yearSet.add(day.date.year);
      }
    }

    final sortedYears = yearSet.toList()..sort();

    return SpecialDaysDataset(
      version: (json['version'] as String?)?.trim() ?? '1.0.0',
      country: ((json['country'] as String?)?.trim() ?? 'TR').toUpperCase(),
      supportedYears: sortedYears,
      days: parsedDays,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'version': version,
      'country': country,
      'supportedYears': supportedYears,
      'days': days.map((d) => d.toJson()).toList(growable: false),
    };
  }
}

class LocalAssetService {
  static const String defaultAssetPath = 'assets/data/tr_special_days.json';

  final AssetBundle _bundle;
  final String _assetPath;

  LocalAssetService({
    AssetBundle? bundle,
    String assetPath = defaultAssetPath,
  })  : _bundle = bundle ?? rootBundle,
        _assetPath = assetPath;

  Future<SpecialDaysDataset> loadBundledDataset() async {
    final rawJson = await _bundle.loadString(_assetPath, cache: false);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid special days root JSON.');
    }
    return SpecialDaysDataset.fromJson(decoded);
  }

  Future<List<SpecialDay>> loadBundledDays() async {
    final dataset = await loadBundledDataset();
    return dataset.days;
  }
}
