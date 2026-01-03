import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:riverpod_annotation/riverpod_annotation.dart'; // Manual for now
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/core/services/sms_service.dart';
import 'package:sms_scheduler_pro/features/campaigns/repository/campaign_repository.dart';

final smsServiceProvider = Provider<SmsService>((ref) {
  return SmsService();
});

final campaignRepositoryProvider = Provider<CampaignRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return CampaignRepository(db);
});

final campaignsProvider = StreamProvider.autoDispose<List<Campaign>>((ref) {
  final repo = ref.watch(campaignRepositoryProvider);
  return repo.watchAllCampaigns();
});
