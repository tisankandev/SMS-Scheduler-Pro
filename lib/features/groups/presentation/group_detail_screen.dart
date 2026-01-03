import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sms_scheduler_pro/features/contacts/presentation/contacts_provider.dart';
import 'package:sms_scheduler_pro/features/groups/presentation/groups_provider.dart';
import 'package:sms_scheduler_pro/features/groups/repository/group_repository.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

class GroupDetailScreen extends ConsumerWidget {
  final int groupId;
  const GroupDetailScreen({super.key, required this.groupId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groupContactsAsync = ref.watch(groupContactsProvider(groupId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Group Members'),
      ),
      body: groupContactsAsync.when(
        data: (contacts) {
          if (contacts.isEmpty) {
            return const Center(child: Text('No members in this group'));
          }
          return ListView.builder(
            itemCount: contacts.length,
            itemBuilder: (context, index) {
              final contact = contacts[index];
              return ListTile(
                title: Text(contact.name),
                subtitle: Text(contact.phone),
                trailing: IconButton(
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: () {
                     ref.read(groupRepositoryProvider).removeContactFromGroup(contact.id);
                  },
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showContactPicker(context, ref),
        label: const Text('Add Members'),
        icon: const Icon(Icons.person_add),
      ),
    );
  }

  void _showContactPicker(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _MultiSelectContactPicker(groupId: groupId),
    );
  }
}

class _MultiSelectContactPicker extends ConsumerStatefulWidget {
  final int groupId;
  const _MultiSelectContactPicker({required this.groupId});

  @override
  ConsumerState<_MultiSelectContactPicker> createState() => _MultiSelectContactPickerState();
}

class _MultiSelectContactPickerState extends ConsumerState<_MultiSelectContactPicker> {
  final Set<Contact> _selectedContacts = {};
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final contactsAsync = ref.watch(contactsProvider(query: _searchQuery));

    return Scaffold(
      appBar: AppBar(
        title: Text('Select Contacts (${_selectedContacts.length})'),
        actions: [
          TextButton(
            onPressed: _selectedContacts.isEmpty
                ? null
                : () async {
                    final contacts = _selectedContacts.map((c) {
                      // Use the first phone number for now. In real app, might want to let user choose.
                      final phone = c.phones.first.number; 
                      return GroupContact(
                        id: 0, // Auto-increment ignores this
                        groupId: widget.groupId,
                        phone: phone,
                        name: c.displayName,
                      );
                    }).toList();
                    
                    await ref.read(groupRepositoryProvider)
                        .addContactsToGroup(widget.groupId, contacts);
                    
                    if (context.mounted) Navigator.pop(context);
                  },
            child: const Text('Add'),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (val) => setState(() => _searchQuery = val),
            ),
          ),
          Expanded(
            child: contactsAsync.when(
              data: (contacts) {
                return ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    final isSelected = _selectedContacts.contains(contact);
                    return CheckboxListTile(
                      value: isSelected,
                      title: Text(contact.displayName),
                      subtitle: Text(contact.phones.isNotEmpty ? contact.phones.first.number : ''),
                      onChanged: (bool? value) {
                        setState(() {
                          if (value == true) {
                            _selectedContacts.add(contact);
                          } else {
                            _selectedContacts.remove(contact);
                          }
                        });
                      },
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Center(child: Text('Error: $e')),
            ),
          ),
        ],
      ),
    );
  }
}
