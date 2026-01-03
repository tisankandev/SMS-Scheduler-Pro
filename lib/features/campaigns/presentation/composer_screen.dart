import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/core/services/sms_service.dart';
import 'package:sms_scheduler_pro/features/campaigns/presentation/campaigns_provider.dart';
import 'package:sms_scheduler_pro/features/campaigns/repository/campaign_repository.dart';
import 'package:sms_scheduler_pro/features/groups/presentation/groups_provider.dart';
import 'package:sms_scheduler_pro/features/templates/presentation/templates_screen.dart';
import 'package:sms_scheduler_pro/core/services/scheduler_provider.dart';

class ComposerScreen extends ConsumerStatefulWidget {
  const ComposerScreen({super.key});

  @override
  ConsumerState<ComposerScreen> createState() => _ComposerScreenState();
}

class _ComposerScreenState extends ConsumerState<ComposerScreen> {
  final _messageController = TextEditingController();
  final _manualRecipientsController = TextEditingController(); // Manual Entry
  final Set<Group> _selectedGroups = {};
  bool _isSending = false;
  double _sendProgress = 0.0;
  String _statusMessage = '';

  @override
  void dispose() {
    _messageController.dispose();
    _manualRecipientsController.dispose();
    super.dispose();
  }

  // --- Logic ---

  Future<void> _sendNow() async {
    final manualText = _manualRecipientsController.text.trim();
    if ((_selectedGroups.isEmpty && manualText.isEmpty) || _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select groups and enter a message')),
      );
      return;
    }

    setState(() {
      _isSending = true;
      _sendProgress = 0.0;
      _statusMessage = 'Preparing...';
    });

    final smsService = ref.read(smsServiceProvider);
    final campaignRepo = ref.read(campaignRepositoryProvider);
    final groupRepo = ref.read(groupRepositoryProvider);

    // 1. Gather Recipients
    List<GroupContact> allRecipients = [];
    for (final group in _selectedGroups) {
      final contacts = await groupRepo.watchGroupContacts(group.id).first;
      allRecipients.addAll(contacts);
    }

    // Add Manual Recipients
    if (manualText.isNotEmpty) {
      final numbers = manualText.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
      for (final num in numbers) {
         allRecipients.add(GroupContact(id: 0, groupId: 0, name: 'Manual Entry', phone: num));
      }
    }
    
    // Unique by phone (simple dedup)
    final uniqueRecipients = <String, GroupContact>{};
    for(var r in allRecipients) {
        uniqueRecipients[r.phone] = r;
    }
    final recipientsList = uniqueRecipients.values.toList();

    if (recipientsList.isEmpty) {
         setState(() => _isSending = false);
         if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No recipients found in selected groups')));
         return;
    }

    // 2. Create Campaign (Running)
    final title = _messageController.text.length > 20 
        ? '${_messageController.text.substring(0, 20)}...' 
        : _messageController.text;
        
    final campaignId = await campaignRepo.createCampaign(
      title: title,
      message: _messageController.text,
      recipients: recipientsList,
    );
    await campaignRepo.updateCampaignStatus(campaignId, 'running');

    // 3. Send Loop
    int sentCount = 0;
    int failedCount = 0;
    final total = recipientsList.length;

    for (int i = 0; i < total; i++) {
      if (!mounted) break; // Check if user left screen (though we ideally block back nav)

      final recipient = recipientsList[i];
      
      setState(() {
        _sendProgress = (i + 1) / total;
        _statusMessage = 'Sending ${i + 1}/$total to ${recipient.name}';
      });

      // Variable replacement
      String finalMsg = _messageController.text
          .replaceAll('{name}', recipient.name)
          .replaceAll('{phone}', recipient.phone);

      final status = await smsService.sendSms(
        phone: recipient.phone,
        message: finalMsg,
      );

      // Log status
      String dbStatus = status == SmsStatus.sent ? 'sent' : 'failed';
      await campaignRepo.updateRecipientStatus(campaignId, recipient.phone, dbStatus);

      if (status == SmsStatus.sent) {
        sentCount++;
      } else {
        failedCount++;
      }

      // Small delay to be nice to the carrier/OS
      await Future.delayed(const Duration(seconds: 1));
    }

    // 4. Finish
    await campaignRepo.updateCampaignStatus(campaignId, 'completed');

    if (mounted) {
      setState(() {
        _isSending = false;
        _statusMessage = 'Done! Sent: $sentCount, Failed: $failedCount';
      });
      
      showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Campaign Finished'),
            content: Text('Sent: $sentCount\nFailed: $failedCount'),
            actions: [
                 TextButton(onPressed: () {
                     Navigator.pop(ctx);
                     context.pop(); // Go back to home
                 }, child: const Text('OK'))
            ]
          )
      );
    }
  }

  void _showGroupPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Consumer(
        builder: (context, ref, _) {
          final groupsAsync = ref.watch(groupsProvider);
          return groupsAsync.when(
            data: (groups) {
              return ListView.builder(
                itemCount: groups.length,
                itemBuilder: (context, index) {
                  final group = groups[index];
                  // Need local state to update the checkbox in standard ListView, 
                  // but simplest is to just use StatefulBuilder or similar if we want live updates inside sheet
                  // For now, simpler: Tap to toggle in the main list? No, sheet is better.
                  // Let's use a Stateful widget wrapper for the sheet or simplest: pop and set state.
                  // Actually, let's just use a multi-select dialog logic here.
                  final isSelected = _selectedGroups.contains(group);
                  return StatefulBuilder(
                    builder: (context, setStateSheet) {
                        return CheckboxListTile(
                        title: Text(group.name),
                        value: isSelected,
                        onChanged: (val) {
                            setStateSheet(() {
                                // this only updates generic state, not the parent _selectedGroups visual in main screen
                                // but we are modifying the reference set object
                            });
                             setState(() {
                                if (val == true) {
                                _selectedGroups.add(group);
                                } else {
                                _selectedGroups.remove(group);
                                }
                            });
                        },
                      );
                    }
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Center(child: Text('Error: $e')),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Campaign')),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Recipients
                const Text('Recipients', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _showGroupPicker,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.group),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_selectedGroups.isEmpty 
                            ? 'Select Groups...' 
                            : '${_selectedGroups.length} groups selected')),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 16),

                // Manual Entry
                TextField(
                  controller: _manualRecipientsController,
                  decoration: const InputDecoration(
                    labelText: 'Manual Phone Numbers (Optional)',
                    hintText: 'Comma separated e.g. +1234567890, 0771234567',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.dialpad),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                
                const SizedBox(height: 16),
                
                // Message
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Message', style: TextStyle(fontWeight: FontWeight.bold)),
                    TextButton.icon(
                        onPressed: _insertTemplate,
                        icon: const Icon(Icons.text_snippet, size: 16),
                        label: const Text('Templates'),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    maxLines: null,
                    expands: true,
                    textAlignVertical: TextAlignVertical.top,
                    decoration: const InputDecoration(
                      hintText: 'Type your message here. Use {name} for contact name.',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Hint: {name} will be replaced by contact name.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 16),

                // Action
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isSending ? null : _scheduleCampaign,
                        icon: const Icon(Icons.schedule),
                        label: const Text('SCHEDULE'),
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.all(16)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _isSending ? null : _sendNow,
                        icon: const Icon(Icons.send),
                        label: const Text('SEND NOW'),
                        style: FilledButton.styleFrom(padding: const EdgeInsets.all(16)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          if (_isSending)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  margin: const EdgeInsets.all(32),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(_statusMessage, style: const TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(value: _sendProgress),
                        const SizedBox(height: 16),
                        const Text('Do not close the app.', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _insertTemplate() async {
    final body = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const TemplatesScreen(isSelectionMode: true),
        fullscreenDialog: true,
      ),
    );

    if (body != null && body is String) {
      final text = _messageController.text;
      final selection = _messageController.selection;
      
      if (selection.isValid && selection.start >= 0) {
        final newText = text.replaceRange(selection.start, selection.end, body);
        _messageController.value = TextEditingValue(
          text: newText,
          selection: TextSelection.collapsed(offset: selection.start + body.length),
        );
      } else {
        _messageController.text = '$text$body';
      }
    }
  }

  Future<void> _scheduleCampaign() async {
     final manualText = _manualRecipientsController.text.trim();
     if ((_selectedGroups.isEmpty && manualText.isEmpty) || _messageController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select groups and enter a message')),
      );
      return;
    }

    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (pickedDate == null) return;

    if (!mounted) return;
    
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now.add(const Duration(minutes: 5))),
    );

    if (pickedTime == null) return;

    final scheduledDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    if (scheduledDateTime.isBefore(now.add(const Duration(minutes: 1)))) {
       if(!mounted) return;
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Schedule time must be at least 1 minute in the future')),
      );
      return;
    }
    
    // Create Campaign
    final campaignRepo = ref.read(campaignRepositoryProvider);
    final scheduler = ref.read(schedulerServiceProvider);
    final groupRepo = ref.read(groupRepositoryProvider);
    
     // Gather Recipients
    List<GroupContact> allRecipients = [];
    for (final group in _selectedGroups) {
      final contacts = await groupRepo.watchGroupContacts(group.id).first;
      allRecipients.addAll(contacts);
    }
    
    // Add Manual Recipients
    if (manualText.isNotEmpty) {
      final numbers = manualText.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
      for (final num in numbers) {
         allRecipients.add(GroupContact(id: 0, groupId: 0, name: 'Manual Entry', phone: num));
      }
    }
    final uniqueRecipients = <String, GroupContact>{};
    for(var r in allRecipients) uniqueRecipients[r.phone] = r;
    final recipientsList = uniqueRecipients.values.toList();
    
    if (recipientsList.isEmpty) {
         if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('No recipients found')));
         return;
    }

    final title = _messageController.text.length > 20 
        ? '${_messageController.text.substring(0, 20)}...' 
        : _messageController.text;

    final campaignId = await campaignRepo.createCampaign(
      title: title,
      message: _messageController.text,
      recipients: recipientsList,
      scheduledAt: scheduledDateTime,
    );
    
    await campaignRepo.updateCampaignStatus(campaignId, 'scheduled');
    
    // Register WorkManager Task
    await scheduler.scheduleCampaign(campaignId, scheduledDateTime);
    
    if (mounted) {
       ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Campaign scheduled for $scheduledDateTime')),
      );
      context.pop();
    }
  }
}
