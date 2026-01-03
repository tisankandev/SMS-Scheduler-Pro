import 'package:drift/drift.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';

class AnalyticsRepository {
  final AppDatabase _db;

  AnalyticsRepository(this._db);

  Future<Map<String, int>> getOverallStats() async {
    final campaigns = await _db.select(_db.campaigns).get();
    int totalCampaigns = campaigns.length;
    int scheduled = campaigns.where((c) => c.state == 'scheduled').length;
    
    // For recipient stats, we need to aggregate
    final recipients = await _db.select(_db.campaignRecipients).get();
    int totalMessages = recipients.length;
    int sent = recipients.where((r) => r.status == 'sent').length;
    int failed = recipients.where((r) => r.status == 'failed').length;
    int pending = recipients.where((r) => r.status == 'pending').length;

    return {
      'totalCampaigns': totalCampaigns,
      'scheduledCampaigns': scheduled,
      'totalMessages': totalMessages,
      'sentMessages': sent,
      'failedMessages': failed,
      'pendingMessages': pending,
    };
  }
}
