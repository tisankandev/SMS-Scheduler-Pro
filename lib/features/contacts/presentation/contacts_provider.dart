import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sms_scheduler_pro/features/contacts/repository/contact_repository.dart';
import 'package:flutter_contacts/flutter_contacts.dart';

part 'contacts_provider.g.dart';

@riverpod
ContactRepository contactRepository(ContactRepositoryRef ref) {
  return ContactRepository();
}

@riverpod
Future<List<Contact>> contacts(ContactsRef ref, {String? query}) async {
  final repository = ref.watch(contactRepositoryProvider);
  return repository.getContacts(query: query);
}
