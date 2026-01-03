import 'package:drift/drift.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';

class TemplateRepository {
  final AppDatabase _db;

  TemplateRepository(this._db);

  Future<int> createTemplate(String title, String body) {
    return _db.into(_db.templates).insert(TemplatesCompanion.insert(
          title: title,
          body: body,
        ));
  }

  Future<void> updateTemplate(int id, String title, String body) {
    return (_db.update(_db.templates)..where((t) => t.id.equals(id))).write(
          TemplatesCompanion(
            title: Value(title),
            body: Value(body),
          ),
        );
  }

  Future<void> deleteTemplate(int id) {
    return (_db.delete(_db.templates)..where((t) => t.id.equals(id))).go();
  }

  Stream<List<Template>> watchAllTemplates() {
    return _db.select(_db.templates).watch();
  }
}
