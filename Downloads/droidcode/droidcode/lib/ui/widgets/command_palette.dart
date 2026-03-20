import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../../core/editor/monaco_bridge.dart';
import '../../core/fs/file_system.dart';

// ─── Command Model ────────────────────────────────────────────────

class Command {
  final String id;
  final String label;
  final String? description;
  final String? shortcut;
  final IconData icon;
  final void Function(BuildContext, WidgetRef) action;

  const Command({
    required this.id,
    required this.label,
    this.description,
    this.shortcut,
    required this.icon,
    required this.action,
  });
}

// ─── Command Palette ──────────────────────────────────────────────

class CommandPalette extends ConsumerStatefulWidget {
  final VoidCallback onClose;
  final void Function(String path) onOpenFile;

  const CommandPalette({
    super.key,
    required this.onClose,
    required this.onOpenFile,
  });

  @override
  ConsumerState<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends ConsumerState<CommandPalette> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  String _query = '';
  int _selectedIndex = 0;

  late final List<Command> _commands;

  @override
  void initState() {
    super.initState();
    _commands = _buildCommands();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  List<Command> _buildCommands() => [
    Command(
      id: 'open-folder',
      label: 'Open Folder',
      shortcut: 'Ctrl+K Ctrl+O',
      icon: Icons.folder_open_outlined,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(fileSystemProvider.notifier).openFolder();
      },
    ),
    Command(
      id: 'format-document',
      label: 'Format Document',
      shortcut: 'Alt+Shift+F',
      icon: Icons.format_align_left_outlined,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).formatDocument();
      },
    ),
    Command(
      id: 'toggle-word-wrap',
      label: 'Toggle Word Wrap',
      shortcut: 'Alt+Z',
      icon: Icons.wrap_text,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).toggleWordWrap();
      },
    ),
    Command(
      id: 'go-to-line',
      label: 'Go to Line...',
      shortcut: 'Ctrl+G',
      icon: Icons.arrow_right_alt,
      action: (ctx, ref) {
        widget.onClose();
        _showGoToLine(ctx, ref);
      },
    ),
    Command(
      id: 'find',
      label: 'Find',
      shortcut: 'Ctrl+F',
      icon: Icons.search,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).openFind();
      },
    ),
    Command(
      id: 'font-larger',
      label: 'Increase Font Size',
      icon: Icons.text_increase,
      action: (ctx, ref) {
        widget.onClose();
        // TODO: read current size and increment
        ref.read(monacoBridgeProvider).setFontSize(15);
      },
    ),
    Command(
      id: 'font-smaller',
      label: 'Decrease Font Size',
      icon: Icons.text_decrease,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).setFontSize(13);
      },
    ),
    Command(
      id: 'theme-dark',
      label: 'Color Theme: Dark+',
      icon: Icons.dark_mode_outlined,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).setTheme('droidcode-dark');
      },
    ),
    Command(
      id: 'theme-light',
      label: 'Color Theme: Light+',
      icon: Icons.light_mode_outlined,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).setTheme('vs');
      },
    ),
    Command(
      id: 'undo',
      label: 'Undo',
      shortcut: 'Ctrl+Z',
      icon: Icons.undo,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).undo();
      },
    ),
    Command(
      id: 'redo',
      label: 'Redo',
      shortcut: 'Ctrl+Y',
      icon: Icons.redo,
      action: (ctx, ref) {
        widget.onClose();
        ref.read(monacoBridgeProvider).redo();
      },
    ),
  ];

  List<Command> get _filtered {
    if (_query.isEmpty) return _commands;
    final q = _query.toLowerCase();
    return _commands
        .where((c) =>
            c.label.toLowerCase().contains(q) ||
            (c.description?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  void _execute(Command cmd) {
    cmd.action(context, ref);
  }

  void _showGoToLine(BuildContext ctx, WidgetRef ref) {
    showDialog(
      context: ctx,
      builder: (_) => _GoToLineDialog(
        onConfirm: (line) => ref.read(monacoBridgeProvider).goToLine(line),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final results = _filtered;

    return GestureDetector(
      onTap: widget.onClose,
      child: Container(
        color: Colors.black54,
        child: Align(
          alignment: const Alignment(0, -0.4),
          child: GestureDetector(
            onTap: () {}, // prevent close on palette tap
            child: KeyboardListener(
              focusNode: FocusNode(),
              onKeyEvent: (event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.escape) {
                    widget.onClose();
                  } else if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
                    setState(() {
                      _selectedIndex = (_selectedIndex + 1).clamp(0, results.length - 1);
                    });
                  } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    setState(() {
                      _selectedIndex = (_selectedIndex - 1).clamp(0, results.length - 1);
                    });
                  } else if (event.logicalKey == LogicalKeyboardKey.enter) {
                    if (results.isNotEmpty) _execute(results[_selectedIndex]);
                  }
                }
              },
              child: Container(
                width: 560,
                constraints: const BoxConstraints(maxHeight: 400),
                decoration: BoxDecoration(
                  color: const Color(0xFF252526),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppColors.accent.withOpacity(0.4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.5),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // ── Search Input ──────────────────────────────
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.search,
                            color: AppColors.textSecondary,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              onChanged: (v) => setState(() {
                                _query = v;
                                _selectedIndex = 0;
                              }),
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                fontSize: 14,
                                color: AppColors.textPrimary,
                              ),
                              decoration: const InputDecoration(
                                hintText: '>  Type a command...',
                                hintStyle: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 14,
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.symmetric(vertical: 14),
                              ),
                              cursorColor: AppColors.accent,
                            ),
                          ),
                          InkWell(
                            onTap: widget.onClose,
                            child: const Icon(
                              Icons.close,
                              color: AppColors.textSecondary,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ── Results ────────────────────────────────────
                    if (results.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'No commands found',
                          style: TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView.builder(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          itemCount: results.length,
                          itemBuilder: (_, i) => _CommandItem(
                            command: results[i],
                            isSelected: i == _selectedIndex,
                            onTap: () => _execute(results[i]),
                            onHover: () => setState(() => _selectedIndex = i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Command Item ─────────────────────────────────────────────────

class _CommandItem extends StatelessWidget {
  final Command command;
  final bool isSelected;
  final VoidCallback onTap;
  final VoidCallback onHover;

  const _CommandItem({
    required this.command,
    required this.isSelected,
    required this.onTap,
    required this.onHover,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => onHover(),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          color: isSelected
              ? AppColors.bg4.withOpacity(0.6)
              : Colors.transparent,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
          child: Row(
            children: [
              Icon(
                command.icon,
                size: 16,
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  command.label,
                  style: TextStyle(
                    fontSize: 13,
                    color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                  ),
                ),
              ),
              if (command.shortcut != null)
                Text(
                  command.shortcut!,
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Go To Line Dialog ────────────────────────────────────────────

class _GoToLineDialog extends StatefulWidget {
  final void Function(int) onConfirm;
  const _GoToLineDialog({required this.onConfirm});

  @override
  State<_GoToLineDialog> createState() => _GoToLineDialogState();
}

class _GoToLineDialogState extends State<_GoToLineDialog> {
  final _ctrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF252526),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Go to Line',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ctrl,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: const TextStyle(
                fontFamily: 'monospace',
                color: AppColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Enter line number',
                hintStyle: const TextStyle(color: AppColors.textMuted),
                filled: true,
                fillColor: AppColors.bg0,
                border: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.border),
                  borderRadius: BorderRadius.circular(4),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: AppColors.accent),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              onSubmitted: (v) {
                final line = int.tryParse(v);
                if (line != null) {
                  widget.onConfirm(line);
                  Navigator.pop(context);
                }
              },
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppColors.textSecondary)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    final line = int.tryParse(_ctrl.text);
                    if (line != null) {
                      widget.onConfirm(line);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Go'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
