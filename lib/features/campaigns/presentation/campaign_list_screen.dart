import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaigns_provider.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaign_search_delegate.dart';

class CampaignListScreen extends ConsumerStatefulWidget {
  const CampaignListScreen({super.key});

  @override
  ConsumerState<CampaignListScreen> createState() => _CampaignListScreenState();
}

class _CampaignListScreenState extends ConsumerState<CampaignListScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final campaignsAsync = ref.watch(campaignsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Campaigns'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              showSearch(context: context, delegate: CampaignSearchDelegate(ref));
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Scheduled'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: campaignsAsync.when(
        data: (campaigns) {
          final scheduled = campaigns.where((c) => 
            c.state == 'scheduled' || c.state == 'running' || c.state == 'draft').toList();
          final history = campaigns.where((c) => 
            c.state == 'completed' || c.state == 'failed' || c.state == 'cancelled').toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _CampaignList(campaigns: scheduled, isHistory: false),
              _CampaignList(campaigns: history, isHistory: true),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/composer'),
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _CampaignList extends StatelessWidget {
  final List<Campaign> campaigns;
  final bool isHistory;

  const _CampaignList({required this.campaigns, required this.isHistory});

  @override
  Widget build(BuildContext context) {
    if (campaigns.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox, size: 64, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text(
              isHistory ? 'No past campaigns' : 'No pending campaigns',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: campaigns.length,
      itemBuilder: (context, index) {
        final campaign = campaigns[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListTile(
            title: Text(campaign.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(campaign.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                if (campaign.scheduledAt != null)
                  Text(
                    'Scheduled: ${DateFormat('MMM d, y h:mm a').format(campaign.scheduledAt!)}',
                    style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                  ),
                if (campaign.state == 'running')
                  const LinearProgressIndicator(), 
              ],
            ),
            trailing: _StatusBadge(status: campaign.state),
            onTap: () => context.push('/campaigns/${campaign.id}'),
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    switch (status) {
      case 'scheduled': color = Colors.orange; break;
      case 'running': color = Colors.blue; break;
      case 'completed': color = Colors.green; break;
      case 'failed': color = Colors.red; break;
      case 'cancelled': color = Colors.grey; break;
      default: color = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
