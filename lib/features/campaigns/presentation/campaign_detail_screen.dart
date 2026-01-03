import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaigns_provider.dart';
import 'package:sms_scheduler_pro/core/services/scheduler_provider.dart';

// Fetch recipients for a campaign
final campaignRecipientsProvider = FutureProvider.autoDispose.family<List<CampaignRecipient>, int>((ref, campaignId) async {
  final db = ref.watch(appDatabaseProvider);
  return (db.select(db.campaignRecipients)..where((t) => t.campaignId.equals(campaignId))).get();
});

class CampaignDetailScreen extends ConsumerWidget {
  final int campaignId;

  const CampaignDetailScreen({super.key, required this.campaignId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final campaignsAsync = ref.watch(campaignsProvider);
    final recipientsAsync = ref.watch(campaignRecipientsProvider(campaignId));

    return Scaffold(
      appBar: AppBar(title: const Text('Campaign Details')),
      body: campaignsAsync.when(
        data: (campaigns) {
          final campaign = campaigns.firstWhere((c) => c.id == campaignId, orElse: () => throw Exception('Not found'));
          
          return Column(
            children: [
              _buildHeader(context, ref, campaign),
              const Divider(),
              Expanded(
                child: recipientsAsync.when(
                  data: (recipients) {
                    if (recipients.isEmpty) return const Center(child: Text('No recipients'));
                    return ListView.builder(
                      itemCount: recipients.length,
                      itemBuilder: (context, index) {
                        final r = recipients[index];
                        return ListTile(
                          leading: CircleAvatar(child: Text(r.name[0])),
                          title: Text(r.name),
                          subtitle: Text(r.phone),
                          trailing: _RecipientStatusBadge(status: r.status),
                        );
                      },
                    );
                  },
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, s) => Center(child: Text('Error loading recipients: $e')),
                ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, Campaign campaign) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(campaign.title, style: Theme.of(context).textTheme.headlineSmall)),
              Container(
                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                 decoration: BoxDecoration(
                   color: Colors.grey[200],
                   borderRadius: BorderRadius.circular(16),
                 ),
                 child: Text(campaign.state.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(campaign.message, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          if (campaign.state == 'scheduled') ...[
             Row(
               children: [
                 const Icon(Icons.schedule, size: 16, color: Colors.orange),
                 const SizedBox(width: 8),
                 Text('Scheduled for: ${DateFormat('MMM d, y h:mm a').format(campaign.scheduledAt!)}'),
               ],
             ),
             const SizedBox(height: 16),
             OutlinedButton.icon(
               onPressed: () => _cancelCampaign(context, ref, campaign),
               icon: const Icon(Icons.cancel, color: Colors.red),
               label: const Text('Cancel Campaign', style: TextStyle(color: Colors.red)),
               style: OutlinedButton.styleFrom(
                 side: const BorderSide(color: Colors.red),
               ),
             ),
          ]
        ],
      ),
    );
  }

  Future<void> _cancelCampaign(BuildContext context, WidgetRef ref, Campaign campaign) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Campaign?'),
        content: const Text('This will stop the scheduled SMS sending.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Yes, Cancel')),
        ],
      ),
    );

    if (confirm == true) {
      // 1. Cancel WorkManager task
      await ref.read(schedulerServiceProvider).cancelSchedule(campaign.id);
      
      // 2. Update DB
      await ref.read(campaignRepositoryProvider).updateCampaignStatus(campaign.id, 'cancelled');
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Campaign Cancelled')));
        context.pop();
      }
    }
  }
}

class _RecipientStatusBadge extends StatelessWidget {
  final String status;
  const _RecipientStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    
    switch(status) {
      case 'sent': icon = Icons.check_circle; color = Colors.green; break;
      case 'failed': icon = Icons.error; color = Colors.red; break;
      case 'pending': icon = Icons.schedule; color = Colors.grey; break;
      default: icon = Icons.help; color = Colors.grey;
    }
    
    return Icon(icon, color: color, size: 20);
  }
}
