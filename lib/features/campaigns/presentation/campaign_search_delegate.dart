import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaigns_provider.dart';

class CampaignSearchDelegate extends SearchDelegate {
  final WidgetRef ref;

  CampaignSearchDelegate(this.ref);

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildList(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildList(context);
  }

  Widget _buildList(BuildContext context) {
    final campaignsAsync = ref.watch(campaignsProvider);

    return campaignsAsync.when(
      data: (campaigns) {
        final filtered = campaigns.where((c) {
          final q = query.toLowerCase();
          return c.title.toLowerCase().contains(q) || c.message.toLowerCase().contains(q);
        }).toList();

        if (filtered.isEmpty) {
          return const Center(child: Text('No matching campaigns found.'));
        }

        return ListView.builder(
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final campaign = filtered[index];
            return ListTile(
              title: Text(campaign.title),
              subtitle: Text(campaign.message, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: Text(campaign.state.toUpperCase(), style: const TextStyle(fontSize: 10)),
              onTap: () {
                close(context, null);
                context.push('/campaigns/${campaign.id}');
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, s) => Center(child: Text('Error: $e')),
    );
  }
}
