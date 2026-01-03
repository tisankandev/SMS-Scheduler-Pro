import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';

class ContactRepository {
  Future<bool> requestPermission() async {
    // We can use permission_handler or flutter_contacts' build-in permission request
    // Using permission_handler for consistency with other permissions
    final status = await Permission.contacts.request();
    return status.isGranted;
  }

  Future<List<Contact>> getContacts({String? query}) async {
    if (!await Permission.contacts.isGranted) {
      return [];
    }

    // specific properties to optimize performance
    final contacts = await FlutterContacts.getContacts(
      withProperties: true,
      withPhoto: false,
      sorted: false, // sorting in Dart is often faster for large lists
    );
    
    // Filter contacts that have at least one phone number
    final validContacts = contacts.where((c) => c.phones.isNotEmpty).toList();

    // Sort in Dart
    validContacts.sort((a, b) => a.displayName.compareTo(b.displayName));

    if (query != null && query.isNotEmpty) {
      final lowerQuery = query.toLowerCase();
      return validContacts.where((c) {
        return c.displayName.toLowerCase().contains(lowerQuery) ||
               c.phones.any((p) => p.number.contains(query));
      }).toList();
    }

    return validContacts;
  }
}
