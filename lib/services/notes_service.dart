import 'dart:io';

import 'package:path_provider/path_provider.dart';

class NoteFile {
  const NoteFile({required this.name, required this.file});

  final String name;
  final File file;
}

class NotesService {
  NotesService._();

  static final NotesService instance = NotesService._();

  Future<Directory> _folder() async {
    final Directory base = await getApplicationDocumentsDirectory();
    final Directory notes = Directory('${base.path}/notes');
    if (!await notes.exists()) {
      await notes.create(recursive: true);
    }
    return notes;
  }

  String _safeName(String name) {
    final String cleaned = name.trim().replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    return cleaned.isEmpty ? 'note' : cleaned;
  }

  Future<List<NoteFile>> list() async {
    final Directory folder = await _folder();
    final List<FileSystemEntity> items = await folder.list().toList();

    final List<NoteFile> notes = [];
    for (final FileSystemEntity item in items) {
      if (item is File && item.path.endsWith('.md')) {
        final String fileName = item.path.split('/').last;
        notes.add(
          NoteFile(
            name: fileName.substring(0, fileName.length - 3),
            file: item,
          ),
        );
      }
    }

    notes.sort((a, b) => a.name.compareTo(b.name));
    return notes;
  }

  Future<String> read(String name) async {
    final Directory folder = await _folder();
    final File file = File('${folder.path}/${_safeName(name)}.md');
    if (!await file.exists()) return '';
    return file.readAsString();
  }

  Future<void> save(String name, String content) async {
    final Directory folder = await _folder();
    final File file = File('${folder.path}/${_safeName(name)}.md');
    await file.writeAsString(content);
  }

  Future<void> delete(String name) async {
    final Directory folder = await _folder();
    final File file = File('${folder.path}/${_safeName(name)}.md');
    if (await file.exists()) {
      await file.delete();
    }
  }
}
