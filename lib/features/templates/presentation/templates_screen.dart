import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sms_scheduler_pro/core/database/database.dart';
import 'package:sms_scheduler_pro/features/templates/presentation/templates_provider.dart';
import 'package:sms_scheduler_pro/features/templates/repository/template_repository.dart';

class TemplatesScreen extends ConsumerWidget {
  final bool isSelectionMode;

  const TemplatesScreen({super.key, this.isSelectionMode = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(templatesProvider);

    return Scaffold(
      appBar: AppBar(title: Text(isSelectionMode ? 'Select Template' : 'Message Templates')),
      body: templatesAsync.when(
        data: (templates) {
          if (templates.isEmpty) {
            return const Center(child: Text('No templates yet. Create one!'));
          }
          return ListView.builder(
            itemCount: templates.length,
            itemBuilder: (context, index) {
              final template = templates[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  title: Text(template.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(template.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  onTap: () {
                    if (isSelectionMode) {
                      Navigator.pop(context, template.body);
                    } else {
                      _showEditDialog(context, ref, template);
                    }
                  },
                  trailing: isSelectionMode 
                      ? null 
                      : IconButton(
                          icon: const Icon(Icons.delete, color: Colors.grey),
                          onPressed: () => _deleteTemplate(context, ref, template.id),
                        ),
                ),
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text('Error: $e')),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateDialog(context, ref),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController(); // Basic for now
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('New Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 8),
            TextField(
              controller: bodyCtrl, 
              decoration: const InputDecoration(labelText: 'Message Body'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
               if (titleCtrl.text.isNotEmpty && bodyCtrl.text.isNotEmpty) {
                 ref.read(templateRepositoryProvider).createTemplate(titleCtrl.text, bodyCtrl.text);
                 Navigator.pop(ctx);
               }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context, WidgetRef ref, Template template) {
    final titleCtrl = TextEditingController(text: template.title);
    final bodyCtrl = TextEditingController(text: template.body);
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Template'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
            const SizedBox(height: 8),
            TextField(
              controller: bodyCtrl, 
              decoration: const InputDecoration(labelText: 'Message Body'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
               if (titleCtrl.text.isNotEmpty && bodyCtrl.text.isNotEmpty) {
                 ref.read(templateRepositoryProvider).updateTemplate(template.id, titleCtrl.text, bodyCtrl.text);
                 Navigator.pop(ctx);
               }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteTemplate(BuildContext context, WidgetRef ref, int id) {
     ref.read(templateRepositoryProvider).deleteTemplate(id);
  }
}
