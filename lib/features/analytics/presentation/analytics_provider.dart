import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/analytics/repository/analytics_repository.dart';

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AnalyticsRepository(db);
});

final analyticsStatsProvider = FutureProvider.autoDispose<Map<String, int>>((ref) {
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getOverallStats();
});
