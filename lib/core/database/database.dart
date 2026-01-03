import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'database.g.dart';

class Groups extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get color => text().nullable()(); // Hex string
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class GroupContacts extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get groupId => integer().references(Groups, #id, onDelete: KeyAction.cascade)();
  TextColumn get phone => text()();
  TextColumn get name => text()();
}

class Templates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get body => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Campaigns extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get message => text()();
  // draft, scheduled, running, paused, completed, failed
  TextColumn get state => text().withDefault(const Constant('draft'))(); 
  DateTimeColumn get scheduledAt => dateTime().nullable()();
  // none, daily, weekly
  TextColumn get recurrence => text().withDefault(const Constant('none'))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class CampaignRecipients extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get campaignId => integer().references(Campaigns, #id, onDelete: KeyAction.cascade)();
  TextColumn get phone => text()();
  TextColumn get name => text()();
  // pending, sent, failed
  TextColumn get status => text().withDefault(const Constant('pending'))();
  DateTimeColumn get sentAt => dateTime().nullable()();
}

@DriftDatabase(tables: [Groups, GroupContacts, Templates, Campaigns, CampaignRecipients])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'db.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}

@riverpod
AppDatabase appDatabase(AppDatabaseRef ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
}
