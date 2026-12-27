import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../services/notes_service.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({super.key, required this.isArabic});

  final bool isArabic;

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  final NotesService _service = NotesService.instance;
  List<NoteFile> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final List<NoteFile> notes = await _service.list();
    if (!mounted) return;
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _openEditor({String? name}) async {
    final String content = name == null ? '' : await _service.read(name);
    if (!mounted) return;

    final TextEditingController titleController =
        TextEditingController(text: name ?? '');
    final TextEditingController bodyController =
        TextEditingController(text: content);

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(widget.isArabic ? 'ملاحظة' : 'Note'),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: widget.isArabic ? 'العنوان' : 'Title',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bodyController,
                  maxLines: 10,
                  decoration: InputDecoration(
                    hintText: widget.isArabic
                        ? 'اكتب بصيغة ماركداون'
                        : 'Write in Markdown',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(widget.isArabic ? 'إلغاء' : 'Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(widget.isArabic ? 'حفظ' : 'Save'),
            ),
          ],
        );
      },
    );

    final String title = titleController.text.trim();
    final String body = bodyController.text;
    titleController.dispose();
    bodyController.dispose();

    if (saved == true && title.isNotEmpty) {
      await _service.save(title, body);
      await _refresh();
    }
  }

  Future<void> _confirmDelete(String name) async {
    final bool? yes = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.card,
          title: Text(widget.isArabic ? 'حذف الملاحظة؟' : 'Delete note?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(widget.isArabic ? 'لا' : 'No'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(widget.isArabic ? 'حذف' : 'Delete'),
            ),
          ],
        );
      },
    );

    if (yes == true) {
      await _service.delete(name);
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openEditor(),
        child: const Icon(Icons.add),
      ),
      body: _notes.isEmpty
          ? Center(
              child: Text(
                widget.isArabic ? 'مفيش ملاحظات لسه' : 'No notes yet',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [
                for (final NoteFile note in _notes)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.description),
                      title: Text(note.name),
                      onTap: () => _openEditor(name: note.name),
                      onLongPress: () => _confirmDelete(note.name),
                    ),
                  ),
              ],
            ),
    );
  }
}
