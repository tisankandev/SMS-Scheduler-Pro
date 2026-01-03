import 'package:workmanager/workmanager.dart';
import 'package:drift/drift.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/campaigns/repository/campaign_repository.dart';
import 'package:sms_scheduler_pro/core/services/sms_service.dart';
import 'package:flutter/widgets.dart'; // For WidgetsFlutterBinding
import 'package:flutter/foundation.dart';

class BackgroundTasks {
  static const String sendCampaign = 'sendCampaignTask';
}

@pragma('vm:entry-point')
void alarmCallback(int id) async {
  // Use 'id' as the campaignId directly
  final campaignId = id;
  
  // Re-initialize dependencies (Isolate-safe)
  // Ensure we ensureInitialized for plugins
  WidgetsFlutterBinding.ensureInitialized();
  
  final db = AppDatabase();
  final campaignRepo = CampaignRepository(db);
  final smsService = SmsService();

  try {
    if (kDebugMode) print('Alarm fired for campaign: $campaignId');

    final campaign = await campaignRepo.getCampaign(campaignId);
    if (campaign == null || campaign.state != 'scheduled') {
       if (kDebugMode) print('Campaign $campaignId not valid for sending.');
       await db.close();
       return;
    }

    // Update to running
    await campaignRepo.updateCampaignStatus(campaignId, 'running');

    // Fetch recipients
    final recipients = await (db.select(db.campaignRecipients)
      ..where((t) => t.campaignId.equals(campaignId) & t.status.equals('pending')))
      .get();

    for (final recipient in recipients) {
       String finalMsg = campaign.message
          .replaceAll('{name}', recipient.name)
          .replaceAll('{phone}', recipient.phone);

       final status = await smsService.sendSms(
         phone: recipient.phone, 
         message: finalMsg
       );
       
       String dbStatus = status == SmsStatus.sent ? 'sent' : 'failed';
       await campaignRepo.updateRecipientStatus(campaignId, recipient.phone, dbStatus);
       
       // Small throttling
       await Future.delayed(const Duration(seconds: 1));
    }
    
    await campaignRepo.updateCampaignStatus(campaignId, 'completed');

  } catch (e) {
    if (kDebugMode) print('Background Error: $e');
    await campaignRepo.updateCampaignStatus(campaignId, 'failed');
  } finally {
    await db.close();
  }
}
