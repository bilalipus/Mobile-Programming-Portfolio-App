import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/asset.dart';

/// Saves small pieces of data on the device with shared_preferences,
/// so they survive when the app is closed.
class StorageService {
  static const _riskScoreKey = 'risk_score';
  static const _capacityKey = 'risk_capacity';
  static const _toleranceKey = 'risk_tolerance';
  static const _assetsKey = 'assets';

  Future<int?> loadRiskScore() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_riskScoreKey);
  }

  Future<void> saveRiskScore(int score) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_riskScoreKey, score);
  }

  /// The two parts of the risk score: ability and willingness.
  Future<(int?, int?)> loadRiskParts() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(_capacityKey), prefs.getInt(_toleranceKey));
  }

  Future<void> saveRiskParts(int capacity, int tolerance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_capacityKey, capacity);
    await prefs.setInt(_toleranceKey, tolerance);
  }

  /// Assets are stored as one JSON text: a list of asset maps.
  Future<List<Asset>> loadAssets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_assetsKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((item) => Asset.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAssets(List<Asset> assets) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(assets.map((asset) => asset.toJson()).toList());
    await prefs.setString(_assetsKey, raw);
  }
}
