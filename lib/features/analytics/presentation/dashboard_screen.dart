import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_scheduler_pro/features/analytics/presentation/analytics_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(analyticsStatsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surfaceVariant.withOpacity(0.3), // Subtle background
      appBar: AppBar(
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Good Day! 👋', style: TextStyle(fontSize: 14, fontWeight: FontWeight.normal)),
            const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(analyticsStatsProvider.future),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Quick Actions Section
              _buildQuickActions(context, colorScheme),
              const SizedBox(height: 24),
              
              const Text('Analytics Overview', 
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5)
              ),
              const SizedBox(height: 16),
              
              // Stats Grid
              statsAsync.when(
                data: (stats) => LayoutBuilder(
                  builder: (context, constraints) {
                    return GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.3,
                      children: [
                        _StatCard(
                          title: 'Sent Messages', 
                          value: stats['sentMessages'].toString(),
                          color: const Color(0xFF4CAF50),
                          icon: Icons.check_circle_outline,
                          onTap: () => context.push('/campaigns'), // History
                        ),
                        _StatCard(
                          title: 'Scheduled', 
                          value: stats['scheduledCampaigns'].toString(),
                          color: const Color(0xFFFF9800),
                          icon: Icons.access_time,
                          onTap: () => context.push('/campaigns'), // Should switch tab ideally
                        ),
                         _StatCard(
                          title: 'Pending', 
                          value: stats['pendingMessages'].toString(),
                          color: const Color(0xFF2196F3),
                          icon: Icons.timelapse,
                          onTap: () => context.push('/campaigns'),
                        ),
                        _StatCard(
                          title: 'Failed', 
                          value: stats['failedMessages'].toString(),
                          color: const Color(0xFFF44336),
                          icon: Icons.warning_amber_rounded,
                          onTap: () => context.push('/campaigns'),
                        ),
                      ],
                    );
                  }
                ),
                loading: () => const SizedBox(
                  height: 200,
                  child: Center(child: CircularProgressIndicator())
                ),
                error: (e, s) => Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Error loading stats: $e', style: const TextStyle(color: Colors.red)),
                ),
              ),
              
              const SizedBox(height: 24),
              // Campaign Summary Teaser could go here
            ],
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (index) {
           if (index == 1) context.push('/campaigns');
           if (index == 2) context.push('/templates');
           if (index == 3) context.push('/contacts');
        },
        indicatorColor: colorScheme.secondaryContainer,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Campaigns',
          ),
          NavigationDestination(
            icon: Icon(Icons.drive_file_rename_outline_outlined),
            selectedIcon: Icon(Icons.drive_file_rename_outline),
            label: 'Templates',
          ),
           NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Contacts',
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, ColorScheme colors) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: colors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Quick Actions', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _ActionButton(
                icon: Icons.add_comment_rounded,
                label: 'New Campaign',
                color: Colors.white,
                textColor: colors.primary,
                onTap: () => context.push('/composer'),
              ),
              const SizedBox(width: 12),
              _ActionButton(
                icon: Icons.group_add_rounded,
                label: 'New Group',
                color: Colors.white.withOpacity(0.2),
                 textColor: Colors.white,
                onTap: () => context.push('/groups'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.color, required this.textColor, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: textColor, size: 28),
                const SizedBox(height: 8),
                Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _StatCard({required this.title, required this.value, required this.color, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white, // Surface color
      elevation: 2,
      shadowColor: Colors.black12,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, height: 1.0)),
                  const SizedBox(height: 4),
                  Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
