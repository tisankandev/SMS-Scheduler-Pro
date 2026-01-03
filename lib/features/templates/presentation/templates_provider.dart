import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/templates/repository/template_repository.dart';

final templateRepositoryProvider = Provider<TemplateRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return TemplateRepository(db);
});

final templatesProvider = StreamProvider.autoDispose<List<Template>>((ref) {
  final repo = ref.watch(templateRepositoryProvider);
  return repo.watchAllTemplates();
});
