import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

// ─── File Tree Node ───────────────────────────────────────────────

class FileNode {
  final String name;
  final String path;
  final bool isDirectory;
  final List<FileNode> children;
  bool isExpanded;

  FileNode({
    required this.name,
    required this.path,
    required this.isDirectory,
    this.children = const [],
    this.isExpanded = false,
  });

  String get extension => isDirectory ? '' : p.extension(name).toLowerCase();

  bool get isHidden => name.startsWith('.');
}

// ─── File System State ────────────────────────────────────────────

class FileSystemState {
  final String? projectPath;
  final String? projectName;
  final FileNode? rootNode;
  final bool isLoading;

  const FileSystemState({
    this.projectPath,
    this.projectName,
    this.rootNode,
    this.isLoading = false,
  });

  bool get hasProject => projectPath != null && rootNode != null;

  FileSystemState copyWith({
    String? projectPath,
    String? projectName,
    FileNode? rootNode,
    bool? isLoading,
  }) {
    return FileSystemState(
      projectPath: projectPath ?? this.projectPath,
      projectName: projectName ?? this.projectName,
      rootNode: rootNode ?? this.rootNode,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

// ─── File System Service ──────────────────────────────────────────

class FileSystemService extends StateNotifier<FileSystemState> {
  FileSystemService() : super(const FileSystemState());

  // ── Open folder ────────────────────────────────────────────────
  Future<bool> openFolder() async {
    try {
      state = state.copyWith(isLoading: true);

      final result = await FilePicker.platform.getDirectoryPath(
        dialogTitle: 'Open Folder',
      );

      if (result == null) {
        state = state.copyWith(isLoading: false);
        return false;
      }

      return await _loadProject(result);
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  // ── Load project from path ─────────────────────────────────────
  Future<bool> _loadProject(String path) async {
    try {
      final dir = Directory(path);
      if (!await dir.exists()) {
        state = state.copyWith(isLoading: false);
        return false;
      }

      final rootNode = await _buildFileTree(dir);

      state = state.copyWith(
        projectPath: path,
        projectName: p.basename(path),
        rootNode: rootNode,
        isLoading: false,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false);
      return false;
    }
  }

  // ── Build file tree recursively ────────────────────────────────
  Future<FileNode> _buildFileTree(Directory dir, {int depth = 0}) async {
    final children = <FileNode>[];

    if (depth < 6) { // Limit recursion depth
      try {
        final entities = await dir.list(followLinks: false).toList();
        entities.sort((a, b) {
          final aIsDir = a is Directory;
          final bIsDir = b is Directory;
          if (aIsDir && !bIsDir) return -1;
          if (!aIsDir && bIsDir) return 1;
          return p.basename(a.path).compareTo(p.basename(b.path));
        });

        for (final entity in entities) {
          final name = p.basename(entity.path);
          // Skip hidden files/dirs and common ignored folders
          if (_shouldIgnore(name)) continue;

          if (entity is Directory) {
            final child = await _buildFileTree(entity, depth: depth + 1);
            children.add(child);
          } else if (entity is File) {
            children.add(FileNode(
              name: name,
              path: entity.path,
              isDirectory: false,
            ));
          }
        }
      } catch (_) {}
    }

    return FileNode(
      name: p.basename(dir.path),
      path: dir.path,
      isDirectory: true,
      children: children,
    );
  }

  bool _shouldIgnore(String name) {
    const ignored = {
      '.git', '.dart_tool', '.idea', '.vscode',
      'node_modules', '__pycache__', '.gradle',
      'build', '.flutter-plugins', '.packages',
    };
    return ignored.contains(name);
  }

  // ── Read file content ──────────────────────────────────────────
  Future<String?> readFile(String path) async {
    try {
      final file = File(path);
      if (await file.exists()) {
        return await file.readAsString();
      }
    } catch (e) {
      // Binary file — return null
    }
    return null;
  }

  // ── Write file content ─────────────────────────────────────────
  Future<bool> writeFile(String path, String content) async {
    try {
      final file = File(path);
      await file.writeAsString(content);
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Create new file ────────────────────────────────────────────
  Future<String?> createFile(String dirPath, String filename) async {
    try {
      final path = p.join(dirPath, filename);
      final file = File(path);
      if (!await file.exists()) {
        await file.create(recursive: true);
        await refreshProject();
        return path;
      }
    } catch (e) {}
    return null;
  }

  // ── Create new folder ──────────────────────────────────────────
  Future<bool> createFolder(String dirPath, String folderName) async {
    try {
      final path = p.join(dirPath, folderName);
      await Directory(path).create(recursive: true);
      await refreshProject();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Delete file or folder ──────────────────────────────────────
  Future<bool> delete(String path) async {
    try {
      final type = await FileSystemEntity.type(path);
      if (type == FileSystemEntityType.directory) {
        await Directory(path).delete(recursive: true);
      } else {
        await File(path).delete();
      }
      await refreshProject();
      return true;
    } catch (e) {
      return false;
    }
  }

  // ── Rename ─────────────────────────────────────────────────────
  Future<String?> rename(String path, String newName) async {
    try {
      final parent = p.dirname(path);
      final newPath = p.join(parent, newName);
      final type = await FileSystemEntity.type(path);

      if (type == FileSystemEntityType.directory) {
        await Directory(path).rename(newPath);
      } else {
        await File(path).rename(newPath);
      }
      await refreshProject();
      return newPath;
    } catch (e) {
      return null;
    }
  }

  // ── Refresh tree ───────────────────────────────────────────────
  Future<void> refreshProject() async {
    if (state.projectPath == null) return;
    await _loadProject(state.projectPath!);
  }

  // ── Get recent projects dir ────────────────────────────────────
  Future<Directory> get projectsDir async {
    final base = await getExternalStorageDirectory() ??
        await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/DroidCode/projects');
    await dir.create(recursive: true);
    return dir;
  }

  // ── Create new project ─────────────────────────────────────────
  Future<bool> createNewProject(String name, String template) async {
    try {
      final base = await projectsDir;
      final projectPath = p.join(base.path, name);
      await Directory(projectPath).create(recursive: true);

      // Apply template
      await _applyTemplate(projectPath, name, template);
      return await _loadProject(projectPath);
    } catch (e) {
      return false;
    }
  }

  Future<void> _applyTemplate(String path, String name, String template) async {
    switch (template) {
      case 'flutter':
        await File(p.join(path, 'main.dart')).writeAsString(
          _flutterTemplate(name));
        await Directory(p.join(path, 'lib')).create();
        await File(p.join(path, 'pubspec.yaml')).writeAsString(
          _pubspecTemplate(name));

      case 'node':
        await File(p.join(path, 'index.js')).writeAsString(
          _nodeTemplate(name));
        await File(p.join(path, 'package.json')).writeAsString(
          _packageJsonTemplate(name));

      case 'python':
        await File(p.join(path, 'main.py')).writeAsString(
          _pythonTemplate(name));
        await File(p.join(path, 'requirements.txt')).writeAsString('');

      default: // blank
        await File(p.join(path, 'README.md')).writeAsString(
          '# $name\n\nA new project.\n');
    }
  }

  String _flutterTemplate(String name) => '''
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '$name',
      home: const Scaffold(
        body: Center(
          child: Text('Hello, $name!'),
        ),
      ),
    );
  }
}
''';

  String _pubspecTemplate(String name) => '''
name: ${name.toLowerCase().replaceAll(' ', '_')}
description: A new Flutter project.
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

flutter:
  uses-material-design: true
''';

  String _nodeTemplate(String name) => '''
const express = require('express');
const app = express();
const port = 3000;

app.get('/', (req, res) => {
  res.send('Hello from $name!');
});

app.listen(port, () => {
  console.log(\`$name listening on port \${port}\`);
});
''';

  String _packageJsonTemplate(String name) => '''{
  "name": "${name.toLowerCase().replaceAll(' ', '-')}",
  "version": "1.0.0",
  "description": "",
  "main": "index.js",
  "scripts": {
    "start": "node index.js",
    "test": "echo \\"Error: no test specified\\" && exit 1"
  }
}
''';

  String _pythonTemplate(String name) => '''
def main():
    print("Hello from $name!")

if __name__ == "__main__":
    main()
''';
}

// ─── Provider ─────────────────────────────────────────────────────

final fileSystemProvider =
    StateNotifierProvider<FileSystemService, FileSystemState>((ref) {
  return FileSystemService();
});
