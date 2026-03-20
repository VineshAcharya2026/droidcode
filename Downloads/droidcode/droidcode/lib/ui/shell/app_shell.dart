import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import 'activity_bar.dart';
import 'sidebar.dart';
import 'editor_area.dart';
import 'panel.dart';
import 'status_bar.dart';
import '../widgets/command_palette.dart';
import '../../core/editor/monaco_bridge.dart';
import '../../core/editor/tab_manager.dart';
import '../../core/fs/file_system.dart';

// ─── Layout State ─────────────────────────────────────────────────

enum SidebarView { explorer, search, git, extensions }

class ShellState {
  final bool sidebarVisible;
  final bool panelVisible;
  final SidebarView sidebarView;
  final double sidebarWidth;
  final double panelHeight;
  final bool commandPaletteOpen;

  const ShellState({
    this.sidebarVisible = true,
    this.panelVisible = false,
    this.sidebarView = SidebarView.explorer,
    this.sidebarWidth = 240,
    this.panelHeight = 220,
    this.commandPaletteOpen = false,
  });

  ShellState copyWith({
    bool? sidebarVisible,
    bool? panelVisible,
    SidebarView? sidebarView,
    double? sidebarWidth,
    double? panelHeight,
    bool? commandPaletteOpen,
  }) {
    return ShellState(
      sidebarVisible: sidebarVisible ?? this.sidebarVisible,
      panelVisible: panelVisible ?? this.panelVisible,
      sidebarView: sidebarView ?? this.sidebarView,
      sidebarWidth: sidebarWidth ?? this.sidebarWidth,
      panelHeight: panelHeight ?? this.panelHeight,
      commandPaletteOpen: commandPaletteOpen ?? this.commandPaletteOpen,
    );
  }
}

final shellStateProvider = StateProvider<ShellState>((ref) => const ShellState());

// ─── App Shell ────────────────────────────────────────────────────

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  @override
  void initState() {
    super.initState();
    _setupMonacoBridgeCallbacks();
    _setupKeyboardShortcuts();
  }

  void _setupMonacoBridgeCallbacks() {
    final bridge = ref.read(monacoBridgeProvider);

    bridge.onSaveFile = (content) async {
      final tabs = ref.read(tabManagerProvider);
      final activeTab = tabs.activeTab;
      if (activeTab == null) return;

      await ref.read(fileSystemProvider.notifier).writeFile(
            activeTab.path,
            content,
          );
      ref.read(tabManagerProvider.notifier).markSaved(activeTab.path);
    };

    bridge.onCommandPalette = () {
      ref.read(shellStateProvider.notifier).update(
            (s) => s.copyWith(commandPaletteOpen: true),
          );
    };

    bridge.onToggleTerminal = () {
      ref.read(shellStateProvider.notifier).update(
            (s) => s.copyWith(panelVisible: !s.panelVisible),
          );
    };

    bridge.onContentChanged = (content) {
      final tabs = ref.read(tabManagerProvider);
      final activeTab = tabs.activeTab;
      if (activeTab != null) {
        ref.read(tabManagerProvider.notifier).updateContent(
              activeTab.path,
              content,
            );
      }
    };
  }

  void _setupKeyboardShortcuts() {
    // Will bind hardware keyboard events
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  bool _handleKeyEvent(KeyEvent event) {
    if (event is! KeyDownEvent) return false;

    final ctrl = HardwareKeyboard.instance.isControlPressed;
    final shift = HardwareKeyboard.instance.isShiftPressed;

    // Ctrl+B → toggle sidebar
    if (ctrl && event.logicalKey == LogicalKeyboardKey.keyB) {
      ref.read(shellStateProvider.notifier).update(
            (s) => s.copyWith(sidebarVisible: !s.sidebarVisible),
          );
      return true;
    }

    // Ctrl+` → toggle terminal panel
    if (ctrl && event.logicalKey == LogicalKeyboardKey.backquote) {
      ref.read(shellStateProvider.notifier).update(
            (s) => s.copyWith(panelVisible: !s.panelVisible),
          );
      return true;
    }

    // Ctrl+Shift+P → command palette
    if (ctrl && shift && event.logicalKey == LogicalKeyboardKey.keyP) {
      ref.read(shellStateProvider.notifier).update(
            (s) => s.copyWith(commandPaletteOpen: true),
          );
      return true;
    }

    // Ctrl+Tab → next tab
    if (ctrl && event.logicalKey == LogicalKeyboardKey.tab) {
      ref.read(tabManagerProvider.notifier).nextTab();
      return true;
    }

    return false;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  // ─── Open file from explorer ─────────────────────────────────
  Future<void> _openFile(String path) async {
    final fs = ref.read(fileSystemProvider.notifier);
    final content = await fs.readFile(path);
    if (content == null) return; // Binary file

    final file = EditorFile(
      path: path,
      name: path.split('/').last,
      content: content,
    );

    ref.read(tabManagerProvider.notifier).openFile(file);
    ref.read(monacoBridgeProvider).openFile(file);
  }

  @override
  Widget build(BuildContext context) {
    final shell = ref.watch(shellStateProvider);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;
    final sidebarWidth = isLandscape ? shell.sidebarWidth : shell.sidebarWidth * 0.85;

    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Main Layout ────────────────────────────────────
            Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      // Activity Bar (leftmost icon strip)
                      ActivityBar(
                        currentView: shell.sidebarView,
                        onViewChanged: (view) {
                          ref.read(shellStateProvider.notifier).update((s) =>
                            s.copyWith(
                              sidebarView: view,
                              sidebarVisible: s.sidebarView == view
                                  ? !s.sidebarVisible
                                  : true,
                            ),
                          );
                        },
                      ),

                      // Sidebar
                      if (shell.sidebarVisible) ...[
                        SidebarPanel(
                          width: sidebarWidth,
                          view: shell.sidebarView,
                          onFileOpen: _openFile,
                        ),
                        // Resize handle
                        _SidebarResizeHandle(
                          onDrag: (delta) {
                            final newWidth =
                                (shell.sidebarWidth + delta).clamp(160.0, 480.0);
                            ref.read(shellStateProvider.notifier).update(
                                  (s) => s.copyWith(sidebarWidth: newWidth),
                                );
                          },
                        ),
                      ],

                      // Editor + Panel area
                      Expanded(
                        child: Column(
                          children: [
                            // Editor
                            Expanded(child: EditorArea()),

                            // Panel (terminal/output)
                            if (shell.panelVisible) ...[
                              _PanelResizeHandle(
                                onDrag: (delta) {
                                  final newH =
                                      (shell.panelHeight - delta).clamp(80.0, 480.0);
                                  ref.read(shellStateProvider.notifier).update(
                                        (s) => s.copyWith(panelHeight: newH),
                                      );
                                },
                              ),
                              SizedBox(
                                height: shell.panelHeight,
                                child: PanelArea(),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Status Bar
                const StatusBar(),
              ],
            ),

            // ── Command Palette Overlay ────────────────────────
            if (shell.commandPaletteOpen)
              CommandPalette(
                onClose: () {
                  ref.read(shellStateProvider.notifier).update(
                        (s) => s.copyWith(commandPaletteOpen: false),
                      );
                },
                onOpenFile: _openFile,
              ),
          ],
        ),
      ),
    );
  }
}

// ─── Resize Handles ───────────────────────────────────────────────

class _SidebarResizeHandle extends StatelessWidget {
  final void Function(double delta) onDrag;
  const _SidebarResizeHandle({required this.onDrag});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (d) => onDrag(d.delta.dx),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        child: Container(
          width: 4,
          color: Colors.transparent,
          child: Center(
            child: Container(
              width: 1,
              color: AppColors.border,
            ),
          ),
        ),
      ),
    );
  }
}

class _PanelResizeHandle extends StatelessWidget {
  final void Function(double delta) onDrag;
  const _PanelResizeHandle({required this.onDrag});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: (d) => onDrag(d.delta.dy),
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeRow,
        child: Container(
          height: 4,
          color: Colors.transparent,
          child: Center(
            child: Container(
              height: 1,
              color: AppColors.border,
            ),
          ),
        ),
      ),
    );
  }
}
