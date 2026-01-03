import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_scheduler_pro/features/contacts/presentation/contacts_provider.dart';
import 'package:sms_scheduler_pro/features/contacts/repository/contact_repository.dart';
import 'dart:async';

class Debouncer {
  final int milliseconds;
  Timer? _timer;

  Debouncer({required this.milliseconds});

  void run(VoidCallback action) {
    _timer?.cancel();
    _timer = Timer(Duration(milliseconds: milliseconds), action);
  }
}

class ContactsScreen extends ConsumerStatefulWidget {
  const ContactsScreen({super.key});

  @override
  ConsumerState<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends ConsumerState<ContactsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final _debouncer = Debouncer(milliseconds: 400); // 400ms delay
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // Request permission on load
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(contactRepositoryProvider).requestPermission().then((granted) {
        if (granted) {
          // Trigger refresh
          ref.invalidate(contactsProvider);
        }
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debouncer.run(() {
      setState(() {
        _searchQuery = value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Watch with current query
    final contactsAsync = ref.watch(contactsProvider(query: _searchQuery));

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: const Text('Contacts'),
        elevation: 0,
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search contacts...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onChanged: _onSearchChanged,
            ),
          ),
          Expanded(
            child: contactsAsync.when(
              data: (contacts) {
                if (contacts.isEmpty) {
                  return Center(
                    child: Column(
                     mainAxisAlignment: MainAxisAlignment.center,
                     children: [
                       Icon(Icons.person_off_outlined, size: 64, color: Colors.grey[400]),
                       const SizedBox(height: 16),
                       const Text('No contacts found', style: TextStyle(color: Colors.grey)),
                     ],
                    ),
                  );
                }
                return ListView.builder(
                  itemCount: contacts.length,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemBuilder: (context, index) {
                    final contact = contacts[index];
                    final initial = contact.displayName.isNotEmpty ? contact.displayName[0].toUpperCase() : '?';
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                      leading: CircleAvatar(
                        backgroundColor: Colors.primaries[contact.displayName.length % Colors.primaries.length].withOpacity(0.2),
                        foregroundColor: Colors.primaries[contact.displayName.length % Colors.primaries.length],
                        child: Text(initial, style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      title: Text(contact.displayName, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(
                        contact.phones.isNotEmpty ? contact.phones.first.number : 'No number',
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }
}
