import 'package:drift/drift.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';

class GroupRepository {
  final AppDatabase _db;

  GroupRepository(this._db);

  Stream<List<Group>> watchAllGroups() {
    return (_db.select(_db.groups)
          ..orderBy([(t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc)]))
        .watch();
  }

  Future<int> createGroup(String name, {String? color}) {
    return _db.into(_db.groups).insert(GroupsCompanion.insert(
          name: name,
          color: Value(color),
        ));
  }

  Future<void> updateGroup(int id, String name) {
    return (_db.update(_db.groups)..where((t) => t.id.equals(id))).write(
      GroupsCompanion(name: Value(name)),
    );
  }

  Future<void> deleteGroup(int id) {
    return (_db.delete(_db.groups)..where((t) => t.id.equals(id))).go();
  }

  // Group Contacts
  Stream<List<GroupContact>> watchGroupContacts(int groupId) {
    return (_db.select(_db.groupContacts)..where((t) => t.groupId.equals(groupId))).watch();
  }

  Future<void> addContactsToGroup(int groupId, List<GroupContact> contacts) async {
    await _db.batch((batch) {
      batch.insertAll(
        _db.groupContacts,
        contacts.map((c) => GroupContactsCompanion.insert(
              groupId: c.groupId,
              phone: c.phone,
              name: c.name,
            )),
      );
    });
  }

  Future<void> removeContactFromGroup(int contactId) {
    return (_db.delete(_db.groupContacts)..where((t) => t.id.equals(contactId))).go();
  }
}
