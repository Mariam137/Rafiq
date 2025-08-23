import 'package:shared_preferences/shared_preferences.dart';

/// Enum for the five user tiers.
enum UserTier { bronze, silver, gold, platinum, diamond }

/// Service to manage user points and tier progression.
class PointsService {
  static final PointsService _instance = PointsService._internal();
  factory PointsService() => _instance;
  PointsService._internal();

  static const String _pointsKey = 'user_points';

  /// Points required for each tier (cumulative).
  static const List<int> _tierThresholds = [0, 100, 300, 700, 1500];

  /// Get current points from local storage.
  Future<int> getCurrentPoints() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_pointsKey) ?? 0;
  }

  /// Add points for an action (e.g., post, scan, check-in).
  Future<int> addPoints(int points) async {
    final prefs = await SharedPreferences.getInstance();
    int current = prefs.getInt(_pointsKey) ?? 0;
    int updated = current + points;
    await prefs.setInt(_pointsKey, updated);
    return updated;
  }

  /// Reset points (for testing or account reset).
  Future<void> resetPoints() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pointsKey, 0);
  }

  /// Get the user's current tier based on points.
  Future<UserTier> getCurrentTier() async {
    int points = await getCurrentPoints();
    for (int i = _tierThresholds.length - 1; i >= 0; i--) {
      if (points >= _tierThresholds[i]) {
        return UserTier.values[i];
      }
    }
    return UserTier.bronze;
  }

  /// Get points needed for next tier, or null if at max tier.
  Future<int?> getPointsToNextTier() async {
    int points = await getCurrentPoints();
    for (int i = 0; i < _tierThresholds.length - 1; i++) {
      if (points < _tierThresholds[i + 1]) {
        return _tierThresholds[i + 1] - points;
      }
    }
    return null; // Already at max tier
  }
}
