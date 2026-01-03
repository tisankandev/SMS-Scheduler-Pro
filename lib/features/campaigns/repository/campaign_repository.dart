import 'package:drift/drift.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';

class CampaignRepository {
  final AppDatabase _db;

  CampaignRepository(this._db);

  Future<int> createCampaign({
    required String title,
    required String message,
    required List<GroupContact> recipients, // Simplified for now
    DateTime? scheduledAt,
    String recurrence = 'none',
  }) async {
    return _db.transaction(() async {
      // 1. Create Campaign
      final campaignId = await _db.into(_db.campaigns).insert(
            CampaignsCompanion.insert(
              title: title,
              message: message,
              state: const Value('draft'),
              scheduledAt: Value(scheduledAt),
              recurrence: Value(recurrence),
            ),
          );

      // 2. Add Recipients
      await _db.batch((batch) {
        batch.insertAll(
          _db.campaignRecipients,
          recipients.map((c) => CampaignRecipientsCompanion.insert(
                campaignId: campaignId,
                phone: c.phone,
                name: c.name,
                status: const Value('pending'),
              )),
        );
      });

      return campaignId;
    });
  }

  Future<Campaign?> getCampaign(int id) {
    return (_db.select(_db.campaigns)..where((t) => t.id.equals(id))).getSingleOrNull();
  }
  
  Stream<List<Campaign>> watchAllCampaigns() {
    return (_db.select(_db.campaigns)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]))
        .watch();
  }

  Future<void> updateCampaignStatus(int id, String status) {
    return (_db.update(_db.campaigns)..where((t) => t.id.equals(id))).write(
      CampaignsCompanion(state: Value(status)),
    );
  }
  
  Future<void> updateRecipientStatus(int campaignId, String phone, String status) {
      // Logic to update status for specific recipient in a campaign
      // This might need a more complex query if phone is not unique per campaign (it should be)
      return (_db.update(_db.campaignRecipients)
        ..where((t) => t.campaignId.equals(campaignId) & t.phone.equals(phone))
      ).write(CampaignRecipientsCompanion(status: Value(status), sentAt: Value(DateTime.now()))); 
  }
}
