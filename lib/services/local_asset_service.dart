import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/special_day.dart';

class LocalAssetService {
  static const String defaultAssetPath = 'assets/data/tr_special_days.json';

  final AssetBundle _bundle;
  final String _assetPath;

  LocalAssetService({
    AssetBundle? bundle,
    String assetPath = defaultAssetPath,
  })  : _bundle = bundle ?? rootBundle,
        _assetPath = assetPath;

  Future<List<SpecialDay>> loadBundledDays() async {
    final rawJson = await _bundle.loadString(_assetPath, cache: false);
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid special days root JSON.');
    }

    final rawDays = decoded['days'];
    if (rawDays is! List) {
      throw const FormatException('Missing "days" array in special days JSON.');
    }

    return rawDays
        .whereType<Map<String, dynamic>>()
        .map(SpecialDay.fromJson)
        .toList(growable: false);
  }
}
