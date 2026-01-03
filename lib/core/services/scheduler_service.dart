import 'package:android_alarm_manager_plus/android_alarm_manager_plus.dart';
import 'package:sms_scheduler_pro/core/background/background_dispatcher.dart';

class SchedulerService {
  Future<void> initialize() async {
    // Initialized in main.dart usually, but we can verify
  }

  Future<void> scheduleCampaign(int campaignId, DateTime scheduledTime) async {
    // AndroidAlarmManager uses an integer ID. We use campaignId.
    // Ensure we don't conflict with other alarms if any.
    
    await AndroidAlarmManager.oneShotAt(
       scheduledTime,
       campaignId, 
       alarmCallback, 
       exact: true,
       wakeup: true, 
       alarmClock: true, // Shows as an alarm clock event, most reliable
       rescheduleOnReboot: true
    );
  }

  Future<void> cancelSchedule(int campaignId) async {
    await AndroidAlarmManager.cancel(campaignId);
  }
}
