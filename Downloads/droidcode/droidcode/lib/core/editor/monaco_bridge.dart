import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:webview_flutter/webview_flutter.dart';

// ─── Models ───────────────────────────────────────────────────────

class EditorFile {
  final String path;
  final String name;
  String content;
  bool isDirty;
  String language;

  EditorFile({
    required this.path,
    required this.name,
    required this.content,
    this.isDirty = false,
    this.language = 'plaintext',
  });

  EditorFile copyWith({String? content, bool? isDirty}) {
    return EditorFile(
      path: path,
      name: name,
      content: content ?? this.content,
      isDirty: isDirty ?? this.isDirty,
      language: language,
    );
  }
}

class CursorPosition {
  final int line;
  final int column;
  const CursorPosition(this.line, this.column);
}

// ─── State ────────────────────────────────────────────────────────

class EditorState {
  final bool isReady;
  final CursorPosition cursor;
  final bool isDirty;
  final String? currentFilePath;

  const EditorState({
    this.isReady = false,
    this.cursor = const CursorPosition(1, 1),
    this.isDirty = false,
    this.currentFilePath,
  });

  EditorState copyWith({
    bool? isReady,
    CursorPosition? cursor,
    bool? isDirty,
    String? currentFilePath,
  }) {
    return EditorState(
      isReady: isReady ?? this.isReady,
      cursor: cursor ?? this.cursor,
      isDirty: isDirty ?? this.isDirty,
      currentFilePath: currentFilePath ?? this.currentFilePath,
    );
  }
}

// ─── Event callbacks ──────────────────────────────────────────────

typedef OnSaveFile       = void Function(String content);
typedef OnContentChanged = void Function(String content);
typedef OnCommandPalette = void Function();
typedef OnToggleTerminal = void Function();

// ─── Monaco Bridge ────────────────────────────────────────────────

class MonacoBridge extends ChangeNotifier {
  WebViewController? _controller;
  EditorState _state = const EditorState();
  String _pendingContent = '';
  String _pendingFilename = '';
  String _pendingLanguage = '';

  // Callbacks
  OnSaveFile?       onSaveFile;
  OnContentChanged? onContentChanged;
  OnCommandPalette? onCommandPalette;
  OnToggleTerminal? onToggleTerminal;

  EditorState get state => _state;

  // ─── Setup ──────────────────────────────────────────────────────

  WebViewController buildController() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFF1E1E1E))
      ..addJavaScriptChannel(
        'FlutterBridge',
        onMessageReceived: _handleMessage,
      )
      ..loadFlutterAsset('assets/monaco/editor.html');

    return _controller!;
  }

  // ─── Incoming messages from Monaco ──────────────────────────────

  void _handleMessage(JavaScriptMessage message) {
    try {
      final data = jsonDecode(message.message) as Map<String, dynamic>;
      final type = data['type'] as String;

      switch (type) {
        case 'editorReady':
          _state = _state.copyWith(isReady: true);
          notifyListeners();
          // Load pending file if any
          if (_pendingFilename.isNotEmpty) {
            _loadFile(_pendingFilename, _pendingContent, _pendingLanguage);
          }

        case 'contentChanged':
          _state = _state.copyWith(isDirty: data['isDirty'] as bool? ?? true);
          onContentChanged?.call(data['content'] as String? ?? '');
          notifyListeners();

        case 'cursorChanged':
          _state = _state.copyWith(
            cursor: CursorPosition(
              data['line'] as int? ?? 1,
              data['column'] as int? ?? 1,
            ),
          );
          notifyListeners();

        case 'saveFile':
          onSaveFile?.call(data['content'] as String? ?? '');
          _state = _state.copyWith(isDirty: false);
          notifyListeners();

        case 'commandPalette':
          onCommandPalette?.call();

        case 'toggleTerminal':
          onToggleTerminal?.call();
      }
    } catch (e) {
      debugPrint('MonacoBridge error: $e');
    }
  }

  // ─── Outgoing API calls to Monaco ───────────────────────────────

  void openFile(EditorFile file) {
    _state = _state.copyWith(currentFilePath: file.path, isDirty: false);
    notifyListeners();

    if (!_state.isReady) {
      _pendingFilename = file.name;
      _pendingContent  = file.content;
      _pendingLanguage = file.language;
      return;
    }
    _loadFile(file.name, file.content, file.language);
  }

  void _loadFile(String name, String content, String language) {
    final escaped = content
        .replaceAll('\\', '\\\\')
        .replaceAll('`', '\\`')
        .replaceAll('\$', '\\\$');

    _runJS(
      "window.EditorAPI.openFile(`$name`, `$escaped`, `$language`)",
    );
  }

  void insertText(String text) {
    final escaped = text.replaceAll('`', '\\`');
    _runJS("window.EditorAPI.insertText(`$escaped`)");
  }

  void formatDocument() {
    _runJS("window.EditorAPI.formatDocument()");
  }

  void setTheme(String theme) {
    _runJS("window.EditorAPI.setTheme('$theme')");
  }

  void setFontSize(int size) {
    _runJS("window.EditorAPI.setFontSize($size)");
  }

  void toggleWordWrap() {
    _runJS("window.EditorAPI.toggleWordWrap()");
  }

  void goToLine(int line, [int column = 1]) {
    _runJS("window.EditorAPI.goToLine($line, $column)");
  }

  void openFind() {
    _runJS("window.EditorAPI.openFind()");
  }

  void undo() => _runJS("window.EditorAPI.undo()");
  void redo() => _runJS("window.EditorAPI.redo()");

  void setDiagnostics(List<Map<String, dynamic>> markers) {
    final json = jsonEncode(markers);
    _runJS("window.EditorAPI.setDiagnostics($json)");
  }

  Future<String> getContent() async {
    final result = await _controller?.runJavaScriptReturningResult(
      "window.EditorAPI.getContent()",
    );
    return result?.toString().replaceAll('"', '') ?? '';
  }

  void _runJS(String js) {
    _controller?.runJavaScript(js).catchError((e) {
      debugPrint('JS error: $e');
    });
  }

  @override
  void dispose() {
    _controller = null;
    super.dispose();
  }
}

// ─── Riverpod Provider ────────────────────────────────────────────

final monacoBridgeProvider = ChangeNotifierProvider<MonacoBridge>((ref) {
  return MonacoBridge();
});
