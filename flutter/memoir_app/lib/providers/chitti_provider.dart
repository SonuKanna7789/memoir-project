import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/chitti_models.dart';
import '../services/api_service.dart';

class ChittiProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  List<ChittiGroup> groups = [];
  ChittiOverview? overview;
  bool loading = false;
  String? error;

  Future<void> loadAll() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _api.getChittiGroups(),
        _api.getChittiOverview(),
      ]);
      groups = results[0] as List<ChittiGroup>;
      overview = results[1] as ChittiOverview;
    } catch (_) {
      error = "Couldn't load chitti groups. Check your internet.";
    }
    loading = false;
    notifyListeners();
  }

  Future<void> createGroup(Map<String, dynamic> data) async {
    try {
      final group = await _api.createChittiGroup(data);
      groups = [group, ...groups];
      overview = ChittiOverview(
        totalGroups: (overview?.totalGroups ?? 0) + 1,
        totalMonthlyCommitment:
            (overview?.totalMonthlyCommitment ?? 0) + (data['monthlyAmount'] as num).toDouble(),
        totalPaidAllGroups: overview?.totalPaidAllGroups ?? 0,
      );
      notifyListeners();
    } catch (e, stackTrace) {
      debugPrint('ChittiProvider.createGroup failed: $e\n$stackTrace');
      rethrow;
    }
  }

  Future<bool> deleteGroup(String id) async {
    try {
      await _api.deleteChittiGroup(id);
      final removed = groups.firstWhere((g) => g.id == id);
      groups = groups.where((g) => g.id != id).toList();
      overview = ChittiOverview(
        totalGroups: (overview?.totalGroups ?? 1) - 1,
        totalMonthlyCommitment:
            (overview?.totalMonthlyCommitment ?? 0) - removed.monthlyAmount,
        totalPaidAllGroups: overview?.totalPaidAllGroups ?? 0,
      );
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }
}
