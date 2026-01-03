import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/groups/repository/group_repository.dart';

part 'groups_provider.g.dart';

@riverpod
GroupRepository groupRepository(GroupRepositoryRef ref) {
  final db = ref.watch(appDatabaseProvider);
  return GroupRepository(db);
}

final groupsProvider = StreamProvider.autoDispose<List<Group>>((ref) {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.watchAllGroups();
});

final groupContactsProvider = StreamProvider.autoDispose.family<List<GroupContact>, int>((ref, groupId) {
  final repo = ref.watch(groupRepositoryProvider);
  return repo.watchGroupContacts(groupId);
});
