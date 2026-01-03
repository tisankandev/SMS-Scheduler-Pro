import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_scheduler_pro/core/services/scheduler_service.dart';

final schedulerServiceProvider = Provider<SchedulerService>((ref) {
  return SchedulerService();
});
